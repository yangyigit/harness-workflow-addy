#!/usr/bin/env bash
# 强制项目级安装或更新 harness-workflow-addy、10 个周期快捷别名 skill 及 dependencies.txt 里的官方技能。
# 用法（必须在你希望作为产物根的工作路径下运行，多仓工作区用工作区根目录）：
#   /path/to/harness-workflow-addy/scripts/install.sh [--update] [--no-aliases] [--dry-run]
#   默认：把本 skill、10 个短名快捷别名 skill（spec/plan/build/test/constraints/review/webperf/a11y/code-simplify/ship）
#         及缺失的官方技能安装到当前工作路径（.agents/skills/），已装的跳过，禁止全局安装
#   --update：再把清单里的项目级官方技能更新到上游最新版
#   --no-aliases：不安装 10 个短名快捷别名 skill
#   --dry-run：只打印将执行的命令，不联网、不写入项目
# 环境变量 SKILL_AGENTS 指定装到哪些工具，默认 "codex antigravity"。
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
agents="${SKILL_AGENTS:-codex antigravity}"
dry_run=false
update=false
install_aliases=true
for arg in "$@"; do
  case "$arg" in
    --dry-run) dry_run=true ;;
    --update) update=true ;;
    --no-aliases) install_aliases=false ;;
    --project) ;; # 兼容旧参数：脚本始终只做项目级安装
    -g|--global)
      echo "错误：本规范强制要求 skills 必须项目级安装，禁止全局安装（请移除 $arg 并在工作路径运行）" >&2
      exit 2
      ;;
    *) echo "未知参数：$arg" >&2; exit 2 ;;
  esac
done

base="$PWD"
if [ "$base" = "$root" ]; then
  echo "错误：请先 cd 到工作路径再运行本脚本，不要在 harness-workflow-addy 自身目录内执行" >&2
  exit 2
fi

skill_dirs=(
  "$base/.agents/skills"
  "$base/.agent/skills"
  "$base/.codex/skills"
  "$base/.claude/skills"
)
echo "项目级安装目标：$base"
echo "产物生成根：${base}（AGENTS.md / CONSTRAINTS.md / docs/agents 等不会写入子仓库）"

run() {
  echo "+ $*"
  # 不给子命令 stdin：npx 会吃掉下面 while read 循环里还没读的清单行
  $dry_run || "$@" </dev/null
}

# 只检查当前工作路径内是否已安装，不回退检查全局目录，避免跨项目隐式依赖。
installed() {
  local dir
  for dir in "${skill_dirs[@]}"; do
    [ -e "$dir/$1/SKILL.md" ] && return 0
  done
  return 1
}

# 本地目录装的 skill 不在 npx skills update 的范围内，所以每次都重装；显式指定主 skill 名，避免误扫 assets/aliases。
# shellcheck disable=SC2086
run npx -y skills add "$root" -y -a $agents --skill harness-workflow-addy

# 为 Codex（$spec 等）及 Antigravity 补齐 10 个对应开发周期的短名快捷别名 skill（项目级安装）。
# 模板文件用 ALIAS.md 命名，避免被技能加载器当成嵌套 SKILL.md 重复注册；
# 安装时只在临时目录还原成 SKILL.md，再交给 skills CLI。
aliases=(spec plan build test constraints review webperf a11y code-simplify ship)
if $install_aliases; then
  missing_aliases=()
  for name in "${aliases[@]}"; do
    template="$root/assets/aliases/skills/$name/ALIAS.md"
    current=""
    for dir in "${skill_dirs[@]}"; do
      [ -f "$dir/$name/SKILL.md" ] && current="$dir/$name" && break
    done
    if [ -n "$current" ] && [ -L "$current" ]; then
      echo "= 工作路径内已有同名别名（符号链接），跳过：$name"
      continue
    fi
    if [ -n "$current" ] && cmp -s "$template" "$current/SKILL.md"; then
      echo "= 工作路径内别名已是最新，跳过：$name"
      continue
    fi
    [ -n "$current" ] && echo "= 工作路径内别名模板有更新，重装：$name"
    missing_aliases+=("$name")
  done
  if [ ${#missing_aliases[@]} -gt 0 ]; then
    stage="$(mktemp -d "${TMPDIR:-/tmp}/harness-aliases.XXXXXX")"
    trap 'rm -rf "${stage:-}"' EXIT
    for name in "${missing_aliases[@]}"; do
      template="$root/assets/aliases/skills/$name/ALIAS.md"
      if [ ! -f "$template" ]; then
        echo "错误：缺少别名模板 $template" >&2
        exit 1
      fi
      mkdir -p "$stage/skills/$name"
      cp "$template" "$stage/skills/$name/SKILL.md"
    done
    # shellcheck disable=SC2086
    run npx -y skills add "$stage" -y -a $agents --skill "${missing_aliases[@]}"
  fi
fi

all=()
while read -r repo names; do
  missing=()
  for name in $names; do
    all+=("$name")
    if installed "$name"; then echo "= 工作路径内已安装，跳过：$name"; else missing+=("$name"); fi
  done
  [ ${#missing[@]} -eq 0 ] && continue
  # shellcheck disable=SC2086
  run npx -y skills add "$repo" -y -a $agents --skill "${missing[@]}"
done < <(grep -vE '^[[:space:]]*(#|$)' "$root/dependencies.txt")

# 只更新项目级经 skills CLI 从 GitHub 装的技能。用户自己链接的同名技能不在锁文件里，不会被改动。
if $update; then
  run npx -y skills update -p -y "${all[@]}"
fi

$dry_run && exit 0

lost=()
for name in "${all[@]}"; do
  installed "$name" || lost+=("$name")
done
if $install_aliases; then
  for name in "${aliases[@]}"; do
    installed "$name" || lost+=("$name")
  done
fi
if [ ${#lost[@]} -gt 0 ]; then
  echo "! 这些技能未在当前工作路径就位，可能是上游改名或删除了：${lost[*]}" >&2
  echo "  请核对 dependencies.txt、assets/aliases/skills/ 与上游仓库 skills/ 目录" >&2
  exit 1
fi
if $install_aliases; then
  echo "完成：本 skill、${#aliases[@]} 个快捷别名和 ${#all[@]} 个官方技能均已项目级安装到 $base"
else
  echo "完成：本 skill 和 ${#all[@]} 个官方技能均已项目级安装到 $base"
fi
