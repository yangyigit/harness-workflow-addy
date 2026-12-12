#!/usr/bin/env bash
# 导出 .scratch/design/ 下的 OpenDesign 原型：单页、单 feature、整包。
# 由 harness-workflow-addy 的 assets/templates/od-prototype.sh 复制而来。
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DESIGN_DIR="$ROOT/.scratch/design"
EXPORT_DIR="$ROOT/.scratch/exports"
OD_APP="/Applications/Open Design.app"
CLI="$OD_APP/Contents/Resources/app/prebundled/daemon/daemon-cli.mjs"
NS="$HOME/Library/Application Support/Open Design/namespaces/release-stable"

die() { printf 'error: %s\n' "$*" >&2; exit 1; }

usage() {
  cat <<'EOF'
用法：scripts/od-prototype.sh <command> [args]

  page <feature>/<file> [--format html|pdf|image|pptx] [--out <path>]
      导出单个页面。默认 html，输出到 .scratch/exports/<feature>/

  feature <feature> [--out <path>]
      打包单个 feature 目录，输出 .scratch/exports/<feature>.zip
      （archive 自动附带 DESIGN-HANDOFF.md、DESIGN-MANIFEST.json）

  all [--out <path>]
      打包整个 .scratch/design/，输出 .scratch/exports/prototypes.zip

  list
      列出 feature 目录

  check
      检查每个 feature 是否有 index.html、是否引用了目录外资源

前提：Open Design.app 正在运行；project id 写在 .scratch/design/README.md。
EOF
}

daemon_port() {
  local health="$NS/data/diagnostics/daemon-health.json" pid
  [ -f "$health" ] || die "找不到 OpenDesign 健康文件，先打开 Open Design.app"
  pid="$(node -p 'require(process.argv[1]).pid' "$health" 2>/dev/null)" || die "读不到 daemon pid"
  lsof -nP -a -p "$pid" -iTCP -sTCP:LISTEN 2>/dev/null \
    | awk 'NR==2{n=split($9,a,":");print a[n]}'
}

project_id() {
  local id
  id="$(sed -n 's/^- id：`\([^`]*\)`.*/\1/p' "$DESIGN_DIR/README.md" 2>/dev/null | head -1)"
  [ -n "$id" ] || die "读不到 project id：在 .scratch/design/README.md 写一行 '- id：\`<project-id>\`'"
  printf '%s' "$id"
}

feature_dirs() {
  local d name
  for d in "$DESIGN_DIR"/*/; do
    [ -d "$d" ] || continue
    name="$(basename "$d")"
    case "$name" in _*|.*) continue ;; esac
    printf '%s\n' "$name"
  done
}

cmd_page() {
  local file="" fmt="html" out="" feature ext port
  while [ $# -gt 0 ]; do
    case "$1" in
      --format) [ $# -ge 2 ] || die "--format 缺值"; fmt="$2"; shift 2 ;;
      --out)    [ $# -ge 2 ] || die "--out 缺值"; out="$2"; shift 2 ;;
      -*)       die "未知参数 $1" ;;
      *)        file="$1"; shift ;;
    esac
  done
  [ -n "$file" ] || die "page 需要页面路径，例如 page login/index.html"
  [ -f "$DESIGN_DIR/$file" ] || die "页面不存在：$file"
  case "$fmt" in
    html|pdf|pptx) ext="$fmt" ;;
    image) ext="png" ;;
    *) die "不支持的格式：$fmt（html|pdf|image|pptx）" ;;
  esac
  feature="${file%%/*}"
  [ "$feature" != "$file" ] || die "页面必须放在 feature 子目录里：<feature>/<file>"
  [ -n "$out" ] || out="$EXPORT_DIR/$feature/$(basename "${file%.*}").$ext"
  mkdir -p "$(dirname "$out")"
  port="$(daemon_port)"
  if [ "$fmt" = image ]; then
    OD_DAEMON_URL="http://127.0.0.1:$port" node "$CLI" export "$file" \
      --project "$(project_id)" --format image --image-format png --out "$out"
  else
    OD_DAEMON_URL="http://127.0.0.1:$port" node "$CLI" export "$file" \
      --project "$(project_id)" --format "$fmt" --out "$out"
  fi
}

archive() {
  local out="$1" root="${2:-}" port url
  port="$(daemon_port)"
  url="http://127.0.0.1:$port/api/projects/$(project_id)/archive"
  [ -n "$root" ] && url="$url?root=$root"
  mkdir -p "$(dirname "$out")"
  curl -fsS -o "$out" "$url" || die "打包失败：$url"
  printf 'wrote %s\n' "$out"
}

cmd_feature() {
  local name="" out=""
  while [ $# -gt 0 ]; do
    case "$1" in
      --out) [ $# -ge 2 ] || die "--out 缺值"; out="$2"; shift 2 ;;
      -*)    die "未知参数 $1" ;;
      *)     name="$1"; shift ;;
    esac
  done
  [ -n "$name" ] || die "feature 需要目录名，例如 feature login"
  [ -d "$DESIGN_DIR/$name" ] || die "feature 目录不存在：$name"
  case "$name" in *[!A-Za-z0-9._-]*) die "feature 名只允许 ASCII 字母数字 . _ -" ;; esac
  [ -n "$out" ] || out="$EXPORT_DIR/$name.zip"
  archive "$out" "$name"
}

cmd_all() {
  local out="$EXPORT_DIR/prototypes.zip"
  if [ $# -gt 0 ]; then
    case "$1" in
      --out) [ $# -ge 2 ] || die "--out 缺值"; out="$2" ;;
      *) die "未知参数 $1" ;;
    esac
  fi
  archive "$out"
}

cmd_list() {
  local name count
  for name in $(feature_dirs); do
    count="$(find "$DESIGN_DIR/$name" -maxdepth 1 -name '*.html' | wc -l | tr -d ' ')"
    printf '%-20s %s page(s)\n' "$name" "$count"
  done
}

cmd_check() {
  local name d f failed=0
  for name in $(feature_dirs); do
    d="$DESIGN_DIR/$name"
    if [ ! -f "$d/index.html" ]; then
      printf 'missing index.html: %s\n' "$name" >&2
      failed=1
    fi
    while IFS= read -r f; do
      if grep -nE '(src|href)="\.\./|url\(\.\./' "$f" >/dev/null 2>&1; then
        printf '外部引用: %s\n' "${f#"$DESIGN_DIR/"}" >&2
        grep -nE '(src|href)="\.\./|url\(\.\./' "$f" | sed 's/^/  /' >&2
        failed=1
      fi
    done < <(find "$d" -type f \( -name '*.html' -o -name '*.css' \) 2>/dev/null)
  done
  [ "$failed" -eq 0 ] && printf 'ok\n'
  return "$failed"
}

cmd="${1:-}"
[ $# -gt 0 ] && shift
case "$cmd" in
  page)    cmd_page "$@" ;;
  feature) cmd_feature "$@" ;;
  all)     cmd_all "$@" ;;
  list)    cmd_list ;;
  check)   cmd_check ;;
  ""|-h|--help|help) usage ;;
  *) usage >&2; exit 2 ;;
esac
