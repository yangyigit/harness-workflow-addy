# AGENTS.md

<!-- 入口文件：只放每次任务都要用的内容。≤200 行，目标 120 行内。细节写进 docs/agents/，可量化质量门禁见 CONSTRAINTS.md。 -->
<!-- 产物根：本文件所在的工作路径。AGENTS.md、CONSTRAINTS.md、docs/agents/、docs/adr/、.scratch/<feature-slug>/ 都留在这里，不下沉到子仓库。 -->

## 项目概览
<项目名>：<一句话，说清做什么、给谁用>。
技术栈：<语言 / 框架 / 构建 / 测试>。仓库形态：<单包 / monorepo>。

## 快速命令
- 安装：`<cmd>`
- 开发：`<cmd>`
- 测试：`<cmd>`
- 完成前必跑：`<cmd>`

## 硬约束
<!-- 不超过 15 条，只写行为与架构上违反会出事的；可量化质量门禁（覆盖率、禁压制等）写在 CONSTRAINTS.md。格式：规则 — 违反的后果 -->
1. 所有依赖 skills 必须项目级安装在本仓库（`.agents/skills/`），禁止全局安装 — 避免跨项目版本漂移与环境不可复现
2. 构建脚本或生成器产出的目录与文件只读，改动走源配置或重新生成；清单见 `docs/agents/generated-files.md` — 手改产物会被下次构建覆盖，并让生成源与产物长期漂移
3. <规则> — <后果>

## 工程原则
<!-- 固定内容，原样写入，不计入硬约束条数。项目已有同义规则的，保留项目原文，只补缺的 -->
1. 选能满足当前需求的最简单实现。不做预防性抽象，不加「万一以后用得上」的配置层
2. 系统分层生长：先跑通最小的端到端版本，能跑了再往上加。不因为未来可能的复杂度，拆掉当前能正常工作的东西
3. 组件保持模块化，关注点分离清楚
4. 优先用成熟、有人维护的第三方库。没有特别硬的理由，不自己重写
5. 动手前先查项目已有依赖能做什么，再决定加新包还是自己写。不要想当然认为库里没有
6. 架构决策按长远做。不接受「先凑合用，以后再说」的临时方案
7. 先看成熟产品怎么解决同一个问题，用验证过的模式，不从零发明

第 1 条和第 6 条不冲突：做的范围取最小，选的方案要经得起长期用。

## 模块地图
| 路径 | 职责 |
|---|---|
| `src/xxx` | <一句话> |

## 文档索引
| 文档 | 内容 | 何时必读 |
|---|---|---|
| `CONSTRAINTS.md` | 可量化质量门禁契约（测试/覆盖率/lint/禁压制） | 每次改代码、跑验证与提交前 |
| `docs/agents/project.md` | 业务、角色、核心流程与 ADR 入口 | 做新功能、看不懂业务名词时 |
| `docs/agents/architecture.md` | 模块职责、依赖方向、边界 | 新增模块、跨模块改动时 |
| `docs/agents/stack.md` | 框架、版本、依赖用法 | 引入依赖、用不熟悉的 API 时 |
| `docs/agents/conventions.md` | 命名、目录、写法、测试、提交 | 每次写代码前 |
| `docs/agents/commands.md` | 全部命令及说明 | 构建、测试、发布出问题时 |
| `docs/agents/generated-files.md` | 自动生成物、只读目录、正确改法与检查命令 | 改代码、新增文件、跑验证与提交前 |
| `docs/agents/progress.md` | 当前任务、基线、待办、简短交接 | 每次开工与收工 |
| `docs/agents/design-artifacts.md` | OpenDesign 设计稿的位置、命名、生命周期 | 我要求设计探索时 |

## 工作流入口
运行时路由完全由 Addy 官方 `using-agent-skills` 负责，所有依赖列在 `harness-workflow-addy` 的 `dependencies.txt`。**硬性规定：所有 skills 必须项目级安装在本工作路径（`.agents/skills/`），禁止全局安装**；工作路径内缺失时在根目录运行 `harness-workflow-addy` 的 `scripts/install.sh`，不凭记忆模仿。

触发方式：**Codex** 可直接用项目级安装的 10 个短名快捷 skill（`$spec`、`$plan`、`$build`、`$test`、`$constraints`、`$review`、`$webperf`、`$a11y`、`$code-simplify`、`$ship`）或 `$<完整技能名>`；**Antigravity** 由 `using-agent-skills` 自动路由，或直接点名短名/完整技能名（注意 `/plan` 为 Antigravity 内置命令，拆任务请点名 `plan` 或 `planning-and-task-breakdown`）；**Claude Code** 若需原生 `/` 补全菜单需另装其插件。

- **Define（澄清与契约）**：需求不清用 `interview-me` / `idea-refine`；大改动先 `spec-driven-development`（快捷：`$spec`）；质量红线由 `constraint-driven-development`（快捷：`$constraints`）写入 `CONSTRAINTS.md`。
- **Plan（拆解）**：`planning-and-task-breakdown`（快捷：`$plan`）将规格拆为可验证的原子任务；规格、计划、任务清单统一写到 `.scratch/<feature-slug>/` 的 `spec.md`、`plan.md`、`todo.md`。
- **Build（实现）**：`incremental-implementation`（快捷：`$build`）薄切片推进，配合 `test-driven-development`（快捷：`$test`）、`context-engineering`、`source-driven-development`、`doubt-driven-development`；按领域选用 `frontend-ui-engineering`、`api-and-interface-design`。
- **Verify（验证与调试）**：排查根因用 `debugging-and-error-recovery`；前端页面实测用 `browser-testing-with-devtools`。
- **Review（评审与专项审计）**：合并前走 `code-review-and-quality`（快捷：`$review`）与 `code-simplification`（快捷：`$code-simplify`）；按需跑 `security-and-hardening`、`performance-optimization`（快捷：`$webperf`）、`accessibility-engineering`（快捷：`$a11y`）。
- **Ship（发布与演进）**：提交与版本走 `git-workflow-and-versioning`，发布走 `shipping-and-launch`（快捷：`$ship`），架构决策记入 `docs/adr/`（`documentation-and-adrs`）；按需启用 `ci-cd-and-automation`、`deprecation-and-migration`、`observability-and-instrumentation`。
- **补位工具（pstack / Matt）**：代码怎么工作 `how`；为何这么设计 `why`；改公共代码前看影响面 `blast-radius`；去文档/PR/注释 AI 腔 `unslop`；模块边界与深模块设计参考 `codebase-design`；定期架构巡检与生成重构 HTML 报告用 `improve-codebase-architecture`（选定候选后切回 Addy 的 `interview-me` / `spec` → `plan` → `build` 与 `documentation-and-adrs`）。
- **设计探索（OpenDesign）**：仅在明确要求时，按 `docs/agents/design-artifacts.md` 在 `.scratch/design/<feature>/` 生成原型，不作为 `spec-driven-development` 的默认产物。
- **入口维护**：`AGENTS.md` 超过 200 行或硬约束超过 15 条时，用 `harness-workflow-addy` 执行 `split`。

## 重申
- <最关键的硬约束 1>
- <最关键的硬约束 2>
- 不改生成物与只读目录，清单见 `docs/agents/generated-files.md`
- 没跑「完成前必跑」的命令并确认满足 `CONSTRAINTS.md`，不算完成
