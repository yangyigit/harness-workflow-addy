---
name: harness-workflow-addy
description: 基于 addyosmani/agent-skills 的项目工程化初始化与维护 skill。负责三件事：一是读代码生成拆分式 AGENTS.md 与 docs/agents/ 专题文档（新项目直接拆，老项目先问），并在缺失时自动串联 constraint-driven-development 生成 CONSTRAINTS.md；二是维护 AGENTS.md 拆分、完成前验证与 docs/agents/progress.md 进度基线；三是通过 dependencies.txt 与 scripts/install.sh 统一管理官方技能依赖。运行时任务路由完全交给官方 using-agent-skills，本 skill 不做二次路由。用于初始化项目、生成或拆分 AGENTS.md、接手老项目、开工/收工更新进度、或安装更新依赖技能。
---

# Harness Workflow (Addy Edition)

这个 skill 不重写开发流程，也不做运行时二次路由：

- **运行时总路由与全生命周期流程**：完全交给 `addyosmani/agent-skills` 官方技能（由 `using-agent-skills` 负责路由，覆盖 Define → Plan → Build → Verify → Review → Ship）
- **代码理解与去 AI 腔补位**：补充 `backnotprop/pstack` 中 Addy 未覆盖的 4 个技能（`how`、`why`、`blast-radius`、`unslop`）
- **深模块设计与架构巡检补位**：补充 `mattpocock/skills` 中 Addy 未覆盖的 2 个技能（`codebase-design`、`improve-codebase-architecture`；巡检选定重构候选后切回 Addy 链路）
- **本 skill 的定位**：只做**项目级工程化外壳**——拆分式 `AGENTS.md` 初始化与维护、`CONSTRAINTS.md` 初始化串联、完成前验证兜底、`progress.md` 进度基线记录、10 个开发周期快捷别名 skill（`assets/aliases/skills/`，模板为 `ALIAS.md`，由 `scripts/install.sh` 安装为项目级 `SKILL.md`，用于补齐 Codex 的 `$spec` / `$plan` / `$build` 等快捷入口），以及依赖技能一键项目级安装/更新

原则是少脚本、多交互，状态只记在 Markdown 里。

## 1. 本 skill 负责的环节

| 环节 | 什么时候 | 细则 |
|---|---|---|
| 初始化 `init` | 仓库没有 `AGENTS.md`；或我说「初始化 / 接手 / 生成 AGENTS」。无 `CONSTRAINTS.md` 时，最后一步自动串联 `constraint-driven-development` | `references/init.md` |
| 拆分 `split` | `AGENTS.md` 超过 200 行，或硬约束超过 15 条 | `references/init.md` 第 4 节 |
| 进度与基线 | 开工读基线、收工更新状态、记录范围外待办 | 读写 `docs/agents/progress.md` |
| 完成前验证 | 声称任务完成之前 | 跑 `AGENTS.md` 里「完成前必跑」命令并贴出真实输出 |
| 依赖安装与更新 | 官方技能未安装，或需要同步上游更新 | 运行本 skill 的 `scripts/install.sh`（先 `--dry-run` 确认） |

日常开发（需求访谈、写 spec、拆任务、TDD、增量实现、调试、代码审查、安全/性能/无障碍审计、发布等）直接由 `using-agent-skills` 与对应的 Addy / pstack 官方技能处理；本 skill 不做额外拦截或重复提示。

## 2. 怎么查找和调用官方技能

**硬性规定：所有技能必须项目级安装在当前仓库内，禁止全局安装或隐式依赖全局技能副本。**

需要读取或触发官方技能（例如 `init` 最后一步串联 `constraint-driven-development`，或我点名某个技能）时，**仅在调用技能时的工作路径**按顺序查找，找到第一个就读其 `SKILL.md` 照做：

1. `.agents/skills/<名字>/SKILL.md`（推荐标准位置）
2. `.agent/skills/<名字>/SKILL.md`
3. `.codex/skills/<名字>/SKILL.md`、`.claude/skills/<名字>/SKILL.md`

规则：
- 官方技能的步骤和本 skill 冲突时，以官方技能为准，本 skill 只补充本仓库的文件分工
- 工作路径内找不到某个官方技能时（即使全局目录存在也视为未就位），告诉我未做项目级安装，问我要不要在工作路径运行 `scripts/install.sh`（需要联网，先用 `--dry-run` 展示将执行的命令），不要凭记忆模仿它的做法
- 不把官方技能的内容抄进本 skill，也不修改官方技能文件；要更新就在工作路径运行 `scripts/install.sh --update`
- 依赖清单在 `dependencies.txt`，增删外部技能时同步更新清单与模板中的「工作流入口」

## 3. 文件分工与约束真源

本 skill 采用**分层互补**的约束与文档结构：流程步骤遵循 Addy 官方技能，规格与计划文件采用 Matt 的 `.scratch/<feature-slug>/` 布局；不强制 `GLOSSARY.md`：

下表所有路径都相对**当前工作路径**（调用技能时的 cwd），不相对某个嵌套 git 仓库。

| 文件 | 内容 | 谁写 |
|---|---|---|
| `AGENTS.md` | 项目导航入口、行为与架构硬约束（≤15 条）、7 条工程原则、工作流入口。≤200 行，目标 120 行内 | 本 skill |
| `CONSTRAINTS.md` | 可量化质量门禁契约（测试/覆盖率/lint/禁止压制规则等） | Addy 的 `constraint-driven-development`（`init` 自动串联） |
| `docs/agents/{project,architecture,stack,conventions,commands}.md` | 按需读取的专题文档（每篇 50-150 行） | 本 skill |
| `docs/agents/progress.md` | 当前任务、验收标准、基线结果、范围外待办、简短交接 | 本 skill |
| `docs/agents/generated-files.md` | 自动生成物与只读目录清单：路径、生成命令、正确改法、检查命令 | 本 skill |
| `docs/agents/design-artifacts.md` | OpenDesign 设计稿约定（项目用 OpenDesign 时才有） | 本 skill |
| `scripts/od-prototype.sh` | OpenDesign 原型导出脚本（项目用 OpenDesign 时才有） | 本 skill |
| `.scratch/design/` | OpenDesign 原型目录，按 feature 分目录（项目用 OpenDesign 时才有） | 本 skill |
| `docs/adr/` | 架构决策记录（ADR） | Addy 的 `documentation-and-adrs` |
| `.scratch/<feature-slug>/spec.md` | 功能规格 | Addy 的 `spec-driven-development` |
| `.scratch/<feature-slug>/plan.md`、`todo.md` | 实现计划与任务清单；需要逐张工单时再加 `issues/NN-<slug>.md` | Addy 的 `planning-and-task-breakdown` |

Addy 官方技能管理的文件（`CONSTRAINTS.md`、`docs/adr/`、规格与计划文档），本 skill 只读和引用，不越权改写其格式约定。模板位于 `assets/templates/`。

### 3.1 产物命名（Matt 布局）

规格、计划、任务清单统一按 Matt（`mattpocock/skills`）的 per-feature 布局落盘，不再使用 Addy 默认的 `spec/SPEC-*.md` 与 `tasks/`：

```text
.scratch/<feature-slug>/
├── spec.md      # 需求规格
├── plan.md      # 实现计划
├── todo.md      # 可勾选的任务清单
└── issues/      # 可选：逐张工单 NN-<slug>.md
```

- `<feature-slug>` 用 kebab-case，与规格里的模块 id 一致，创建后不改名
- 一个能力一个目录；跨模块计划先在 `.scratch/<initiative-slug>/capability-map.md` 写能力地图，再为每个模块建自己的 `<feature-slug>/`
- 这是文件位置约定，不改变 Addy 官方技能的步骤；官方模板里的 `tasks/plan.md`、`tasks/todo.md`、`spec/SPEC-*.md` 一律替换为本节路径
- `.scratch/design/` 仍只用于 OpenDesign 原型，不与规格目录混用
- `.scratch/` 默认是本地工作区；项目要求规格入库时，放行该目录而不是改文件名

## 4. 产物根锚定（当前工作路径）

生成文件时，**唯一产物根是调用技能时的工作路径**（`$PWD`，下称工作路径），不是 `git rev-parse` 找到的某个仓库根，也不是工作路径下的子项目。

1. `AGENTS.md`、`CONSTRAINTS.md`、`docs/agents/`、`docs/adr/`、`.scratch/<feature-slug>/` 以及 OpenDesign 骨架等 harness 产物，全部写到工作路径下
2. 工作路径是多仓聚合目录（本身不是 git 仓库、下面有多个独立仓库）时，仍以工作路径为根；不要因为子目录是 git 仓库就把产物下沉进去
3. 子仓库只放代码改动。需要进入子仓库执行命令或修改代码时，先把 cwd 切进去，做完再回到工作路径；文档与计划产物不跟着 cwd 走
4. 只有用户在当次任务中明确要求「写到某个子仓库」时，才把产物写进该子仓库；否则一律留在工作路径
5. 已有子仓库里存在同名产物时，不回写、不覆盖、不搬移；需要合并时先问用户，并默认以工作路径下的版本为准

## 5. 开工与收工（轻量约定）

- **开工 / 续接**（「继续 / 接着做 / 上次那个」）：先读 `AGENTS.md` 和 `docs/agents/progress.md`，跑一次「完成前必跑」确认基线；用两三句话说明上次进度、基线状态和下一步，基线为绿即可直接推进，基线为红先汇报。
- **收工**（「收工 / 今天先这样」）：更新 `docs/agents/progress.md` 的当前任务进度、最新基线、范围外待办和一行交接摘要（保留最近 5 条）。

## 6. 硬约束

1. 没跑过「完成前必跑」验证命令，不说「完成」。验证失败时，不许改断言、加 skip、加 `@ts-ignore`/`eslint-disable` 或调低阈值
2. 顺手发现的范围外问题，记进 `docs/agents/progress.md` 的「待办」，不做任务范围外的重构
3. 开工前基线是红的，先告诉我，不在红基线上叠新功能
4. 写进 `AGENTS.md` 的每条硬约束必须写清违反后果；说不清就不写
5. 改完 `AGENTS.md` 后，行数超过 200 或硬约束超过 15 条，提示运行 `split`
6. 老项目已有的规则文件（`CLAUDE.md`、`.cursorrules`、`.github/copilot-instructions.md` 等），未经同意不删除、不覆盖
7. 所有依赖技能必须项目级安装到当前工作路径（`.agents/skills/`），禁止全局安装；不复制、不改写官方技能，工作路径内缺失时提示在工作路径运行 `scripts/install.sh`
8. 一切生成文件以调用时的工作路径为根，不写入其下的子仓库；用户在当次任务中明确指定子仓库时除外
9. 工作路径本身不是 git 仓库时，不为放产物而 `git init`；提交仍在对应子仓库内完成
10. 动手前先读该仓构建脚本、生成器配置与 `docs/agents/generated-files.md`；凡脚本生成或带 `auto-generated` / `Generated by` / `Do not edit manually` 标记的目录和文件只读，改动走源配置或重新生成 — 手改产物会被下次构建覆盖，并让生成源与产物长期漂移

## 7. 参考文档

| 文档 | 何时读 |
|---|---|
| `references/init.md` | 初始化项目、生成或拆分 `AGENTS.md`、串联 `constraint-driven-development` |
| `dependencies.txt` | 查看或维护依赖的官方技能清单 |
| `docs/GUIDE.md` | 需要了解完整设计背景、安装细节或排查问题时 |
