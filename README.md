# harness-workflow-addy

基于 [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills) 改造的项目工程化初始化与维护 skill，面向 Codex、Antigravity 等 coding agent。运行时路由和全生命周期流程完全交给 Addy 官方技能，额外补充 [pstack](https://github.com/backnotprop/pstack) 的 4 个代码理解与去 AI 腔技能，以及 [Matt Pocock](https://github.com/mattpocock/skills) 的 2 个深模块设计与架构巡检技能。

它只做四件事：

1. **拆分式 `AGENTS.md` 初始化与维护**：读代码生成入口 `AGENTS.md`（≤200 行，目标 120 行内）和 `docs/agents/` 专题文档。新项目直接拆，老项目先问；入口固定写入「7 条工程原则」与精简工作流入口，可选生成 OpenDesign 原型骨架；无 `CONSTRAINTS.md` 时，初始化最后一步自动串联 `constraint-driven-development` 生成质量门禁契约。
2. **分层约束治理**：`AGENTS.md` 管行为与架构硬约束（≤15 条），`CONSTRAINTS.md` 管可量化质量门禁，两者互补不重复。
3. **基线与进度兜底**：通过 `docs/agents/progress.md` 记录当前任务、验收标准、完成前必跑基线、范围外待办与简短交接；未跑验证不说完成。
4. **依赖统一安装与 10 个快捷入口补齐**：通过 `dependencies.txt`、`assets/aliases/skills/` 和 `scripts/install.sh` 一键项目级安装本 skill、10 个周期短名快捷别名 skill（补齐 Codex 的 `$spec` / `$plan` / `$build` 等入口）与 32 个上游官方技能。别名模板以 `ALIAS.md` 存放，安装时才还原为 `SKILL.md`，避免加载器递归扫描出重复技能。

原则是少脚本、多交互，状态只记在 Markdown 里。拆分规则参考 [为什么一个巨大的指令文件会失败](https://walkinglabs.github.io/learn-harness-engineering/zh/lectures/lecture-04-why-one-giant-instruction-file-fails/)。

完整说明（与原 `harness-workflow` 的差异、设计理念、工作原理、安装、使用、常见问题）见 [docs/GUIDE.md](docs/GUIDE.md)。

## 安装（强制项目级）

需要 Node.js（用来跑 `npx skills`）、bash 和网络。

**硬性规定：所有 skills 必须项目级安装到当前工作路径（`.agents/skills/`），禁止全局安装。** 请先 `cd` 到你希望作为产物根的工作路径再运行脚本；多仓工作区用工作区根目录，不要进子仓库：

```bash
cd /path/to/your-project
/path/to/harness-workflow-addy/scripts/install.sh --dry-run   # 先看会执行哪些命令
/path/to/harness-workflow-addy/scripts/install.sh
```

脚本会先从本地目录把本 skill 和 10 个开发周期短名快捷别名 skill（`spec`、`plan`、`build`、`test`、`constraints`、`review`、`webperf`、`a11y`、`code-simplify`、`ship`）装到当前工作路径的 `.agents/skills/`（如不需要别名可加 `--no-aliases`），再按 `dependencies.txt` 补装缺失的官方技能，并生成该工作路径下的 `skills-lock.json`。判断「已安装」时只看该工作路径内的目录，不看全局；内容没变的会跳过，别名模板更新后会自动重装，符号链接的同名技能不覆盖。`.agents/` 和 `skills-lock.json` 要不要进 git，由项目自己的 `.gitignore` 决定。

默认装到 Codex 和 Antigravity。要换别的工具，用 `SKILL_AGENTS` 指定，名字以 `npx skills` 支持的为准：

```bash
cd /path/to/your-project
SKILL_AGENTS="codex antigravity claude-code" /path/to/harness-workflow-addy/scripts/install.sh
```

## 产物根（当前工作路径）

技能生成的所有文件都以**调用时的工作路径**（`$PWD`）为根，不跟随嵌套 git 仓库：

- `AGENTS.md`、`CONSTRAINTS.md`、`docs/agents/`、`docs/adr/`、`.scratch/<feature-slug>/`、`.scratch/design/` 都放在工作路径下
- 工作路径是多仓聚合目录时，只生成一套文档；不会在每个子仓库里各生成 `AGENTS.md` 或 `docs/agents/`
- 子仓库只放代码改动；需要进入子仓库读代码或跑命令时，做完回到工作路径继续写文档
- 只有用户明确要求写进某个子仓库时，产物才会写进去

## 更新

在工作路径运行：

```bash
cd /path/to/your-project
/path/to/harness-workflow-addy/scripts/install.sh --update
```

`--update` 会依次执行：

1. 重装本 skill 到当前工作路径（本地目录安装的 skill 不在 `npx skills update` 范围内，修改本 skill 后也需执行）
2. 补装清单里当前工作路径缺失的官方技能
3. 对清单里的技能运行 `npx skills update -p -y`，与上游比对，有变化才更新
4. 检查清单里的全部技能是否已在工作路径内就位；缺失时列出名字并以退出码 1 结束

## 依赖的官方技能

完整清单见 `dependencies.txt`（共 32 个）：

| 来源 | 阶段 / 作用 | 技能 |
|---|---|---|
| `addyosmani/agent-skills` | Meta（总路由） | `using-agent-skills` |
| `addyosmani/agent-skills` | Define | `interview-me`、`idea-refine`、`spec-driven-development`、`constraint-driven-development` |
| `addyosmani/agent-skills` | Plan | `planning-and-task-breakdown` |
| `addyosmani/agent-skills` | Build | `incremental-implementation`、`test-driven-development`、`context-engineering`、`source-driven-development`、`doubt-driven-development`、`frontend-ui-engineering`、`api-and-interface-design` |
| `addyosmani/agent-skills` | Verify | `browser-testing-with-devtools`、`debugging-and-error-recovery` |
| `addyosmani/agent-skills` | Review | `code-review-and-quality`、`code-simplification`、`security-and-hardening`、`performance-optimization`、`accessibility-engineering` |
| `addyosmani/agent-skills` | Ship | `git-workflow-and-versioning`、`ci-cd-and-automation`、`deprecation-and-migration`、`documentation-and-adrs`、`observability-and-instrumentation`、`shipping-and-launch` |
| `backnotprop/pstack` | 补位（代码理解 / 影响面 / 去 AI 腔） | `how`、`why`、`blast-radius`、`unslop` |
| `mattpocock/skills` | 补位（深模块设计 / 架构巡检 HTML 报告） | `codebase-design`、`improve-codebase-architecture` |

已移除与 Addy `doubt-driven-development` / `security-and-hardening` 冲突的 pstack `interrogate`（及子依赖 `arena`、`in-your-own-words`）；`improve-codebase-architecture` 仅用于热点巡检与 HTML 重构提案，选定候选后切回 Addy 链路（不额外拉取 `grilling` / `domain-modeling`）。

## 10 个周期快捷别名（为 Codex 等非 Claude 工具补齐）

Addy 原仓库的 10 个 `/` 斜杠命令属于 Claude Code 插件专属（`.claude/commands/`），`npx skills add` 不会安装，且 Codex 官方已废弃旧版 `.codex/prompts/`、统一改为 `.agents/skills/`。本 skill 在 `assets/aliases/skills/` 提供了 10 个极薄的项目级转发别名模板（文件名为 `ALIAS.md`，由 `scripts/install.sh` 在临时目录还原成 `SKILL.md` 后安装，避免被技能加载器当成嵌套技能重复注册），只负责指向同一工作路径内对应的官方 `SKILL.md`（不抄写官方内容）：

| 快捷别名 | Codex 触发 | 转发的目标官方技能（主 + 联动） | 阶段 / 作用 |
|---|---|---|---|
| `spec` | `$spec` | `spec-driven-development`（需求模糊联动 `interview-me`） | Define：先写规格 |
| `plan` | `$plan` | `planning-and-task-breakdown` | Plan：拆原子任务 |
| `build` | `$build` | `incremental-implementation` + `test-driven-development`（有契约时含 `constraint-driven-development`） | Build：TDD 薄切片实现 |
| `test` | `$test` | `test-driven-development`（修 Bug 联动 `debugging-and-error-recovery`，页面实测联动 `browser-testing-with-devtools`） | Verify：测试证明与复现 |
| `constraints` | `$constraints` | `constraint-driven-development` | 质量门禁契约 `CONSTRAINTS.md` |
| `review` | `$review` | `code-review-and-quality`（涉及安全边界联动 `security-and-hardening`） | Review：合并前多轴审查 |
| `webperf` | `$webperf` | `performance-optimization` + `browser-testing-with-devtools` | Review：前端 Web 性能审计 |
| `a11y` | `$a11y` | `accessibility-engineering` + `browser-testing-with-devtools` | Review：WCAG 无障碍审计 |
| `code-simplify` | `$code-simplify` | `code-simplification` | Review：代码简化 |
| `ship` | `$ship` | `shipping-and-launch` + `code-review-and-quality` + `security-and-hardening` + `test-driven-development` + `git-workflow-and-versioning`（前端加 `performance-optimization` / `accessibility-engineering`） | Ship：多角色综合把关与上线 |

## 怎么用

- **初始化项目**：在项目里说「初始化」或「生成 AGENTS.md」。agent 会读代码、生成拆分式 `AGENTS.md` 与 `docs/agents/` 专题文档，并在缺少 `CONSTRAINTS.md` 时自动进入 `constraint-driven-development` 生成质量契约。
- **日常开发**：
  - **Codex**：直接输入 `$spec`、`$plan`、`$build`、`$test`、`$constraints`、`$review`、`$webperf`、`$a11y`、`$code-simplify`、`$ship`（或 `$<完整技能名>`），也可自然语言交由 `using-agent-skills` 路由。
  - **Antigravity**：自然语言由 `using-agent-skills` 自动路由，或直接点名上述短名 / 完整技能名（注意 `/plan` 是 Antigravity 内置斜杠命令，拆任务请直接点名 `plan` 或 `planning-and-task-breakdown`）。
  - **Claude Code**：若需原生 `/` 下拉补全，需额外通过 Claude Code 插件市场安装；通过本项目脚本安装时同样可直接点名短名或完整技能名。
  - 补位技能：`how`、`why`、`blast-radius`、`unslop`、`codebase-design`、`improve-codebase-architecture`。
- **开工 / 收工**：说「继续」时先读 `docs/agents/progress.md` 并跑基线；说「收工」时更新进度、基线、待办和一行交接。
- **精简拆分**：当 `AGENTS.md` 超过 200 行或硬约束超过 15 条时，说「拆分 AGENTS.md」运行 `split`。

## 生成到工作路径里的文件

下表路径都相对调用技能时的工作路径。

| 文件 | 谁写 |
|---|---|
| `AGENTS.md`、`docs/agents/{project,architecture,stack,conventions,commands,generated-files,progress}.md` | 本 skill |
| `CONSTRAINTS.md` | `constraint-driven-development`（`init` 自动串联） |
| `docs/agents/design-artifacts.md`、`scripts/od-prototype.sh`、`.scratch/design/`（项目用 OpenDesign 时才有） | 本 skill |
| `docs/adr/` | `documentation-and-adrs` |
| `.scratch/<feature-slug>/spec.md`、`plan.md`、`todo.md`（可选 `issues/NN-<slug>.md`） | `spec-driven-development`、`planning-and-task-breakdown` |

## 目录结构

```text
harness-workflow-addy/
├── SKILL.md              定位、自有环节、文件分工、硬约束与查找路径
├── README.md             快速上手
├── dependencies.txt      32 个上游官方技能清单
├── docs/GUIDE.md         完整说明文档
├── scripts/install.sh    安装与更新脚本
├── references/
│   └── init.md           初始化、AGENTS.md 拆分与 constraint-driven-development 串联
└── assets/
    ├── aliases/skills/   10 个开发周期短名快捷别名模板（<name>/ALIAS.md，安装时还原为 SKILL.md）
    └── templates/        AGENTS.md、专题文档和 OpenDesign 导出脚本模板
```

## 修改本 skill

- 增删外部技能时，同步修改 `dependencies.txt` 和 `assets/templates/AGENTS.md` 的「工作流入口」
- 不要把官方技能的内容抄进来，保持薄外壳
- 改完后在工作路径重新运行 `/path/to/harness-workflow-addy/scripts/install.sh`，让工作路径内已安装的副本生效
