# harness-workflow-addy 说明文档

README 是速查，本文说明本项目基于 `harness-workflow` 改造成 `addyosmani/agent-skills` 体系后的设计决策、冲突取舍、工作原理、安装与日常用法。

## 1. 它是什么

一个面向 Codex、Antigravity 等编码 agent 的**项目工程化初始化与维护 skill**。它本身不重写开发流程，也不做运行时二次路由，专注四件事：

- **初始化与拆分维护**：读项目代码，生成拆分式 `AGENTS.md`（≤200 行，目标 120 行内）和 `docs/agents/` 专题文档，并在缺少 `CONSTRAINTS.md` 时自动串联 `constraint-driven-development` 引导生成质量门禁契约。
- **分层约束治理**：`AGENTS.md` 负责行为与架构硬约束（≤15 条），`CONSTRAINTS.md` 负责可量化质量底线（覆盖率、lint、禁止压制规则等），职责清晰不打架。
- **进度与基线兜底**：用 `docs/agents/progress.md` 记录当前任务、基线结果、范围外待办与简短交接；未跑「完成前必跑」命令不说完成。
- **依赖管理**：用 `dependencies.txt` 和 `scripts/install.sh` 统一安装与更新本 skill 及上游 32 个官方技能。

具体开发工作流与运行时调度交给三套上游官方技能：

| 来源 | 仓库 | 角色 |
|---|---|---|
| Addy Osmani Agent Skills | `addyosmani/agent-skills` | 官方总路由（`using-agent-skills`）+ 6 阶段全生命周期（Define → Plan → Build → Verify → Review → Ship，共 26 个技能） |
| pstack | `backnotprop/pstack` | 补位 4 个 Addy 未覆盖的技能：代码理解（`how`、`why`）、影响面（`blast-radius`）、去文档/PR AI 腔（`unslop`） |
| Matt Pocock | `mattpocock/skills` | 补位 2 个 Addy 未覆盖的架构深化技能：深模块设计语汇（`codebase-design`）与热点架构巡检/HTML 报告（`improve-codebase-architecture`）；选定重构候选后切回 Addy 链路 |

## 2. 与原 `harness-workflow` 的核心差异（冲突取舍记录）

| 维度 | 原 `harness-workflow`（Matt + pstack） | 新 `harness-workflow-addy`（Addy + pstack + Matt 架构补位） | 取舍原因 |
|---|---|---|---|
| **运行时总路由** | 自带 `signals.md` + `playbooks.md`（定规模 + 剧本 + 编号提示） | 交给 Addy 官方 `using-agent-skills`，本 skill 不做二次路由 | 避免双层路由冲突和上下文冗余 |
| **外部依赖** | `mattpocock/skills`（21 个）+ `pstack`（7 个） | `addyosmani/agent-skills` 全量（26 个）+ `pstack` 4 个补位 + `mattpocock/skills` 2 个架构补位（`codebase-design`、`improve-codebase-architecture`） | 移除冲突的 `interrogate` 与 Matt 流程技能，只保留 Addy 未覆盖的真实补位 |
| **硬约束真源** | 全部收敛在 `AGENTS.md` + `docs/agents/conventions.md` | 分层互补：`AGENTS.md` 管行为与架构硬约束（≤15 条），`CONSTRAINTS.md` 管可量化质量门禁契约 | 兼容 Addy 的 `constraint-driven-development` 同时保持入口精简 |
| **过程工件路径** | 强约定 `.scratch/<feature>/` 与 `GLOSSARY.md` | 沿用 Matt 的 per-feature 布局：`.scratch/<feature-slug>/spec.md`、`plan.md`、`todo.md`；`docs/adr/` 交由 `documentation-and-adrs` 维护 | 与既有 Matt 工作流保持同一套文件命名，减少切换成本 |
| **`init` 收尾动作** | 自动运行 `setup-matt-pocock-skills` | 若无 `CONSTRAINTS.md`，自动串联 `constraint-driven-development` 引导生成 | 与 Addy 质量契约体系自然衔接 |
| **多仓适配** | 模板含 `projects/<repo>` 多仓说明 | 移除多仓特化，专注标准单仓（monorepo 仍在概览与模块地图中支持） | 精简 `AGENTS.md` 模板行数 |
| **产物根** | 以项目 / git 仓库根为准 | 以调用时的工作路径（`$PWD`）为准，多仓聚合目录不下沉到子仓库 | 避免同一套文档被写进每个子仓，计划和规格也能集中审阅 |
| **保留的自有功能** | 拆分式 `AGENTS.md` + `docs/agents/`、7 条工程原则、`progress.md`、`install.sh`、精简工作流入口、OpenDesign | **全部保留**，并适配 Addy 技能与路径 | 保留原项目最有效的工程化治理外壳 |
| **默认安装目标** | `codex claude-code`（默认全局，可选 `--project`） | `codex antigravity`（**强制项目级安装**，禁止全局安装） | 贴合当前主力工具链，避免跨项目技能漂移 |

## 3. 设计理念

### 3.1 只做工程外壳，不做双层路由

`addyosmani/agent-skills` 自带完整的元路由 `using-agent-skills` 与防敷衍反合理化机制（Anti-Rationalization Tables）。本 skill 不再叠加一层信号提示器，也不抄写官方技能内容：
- 官方技能升级时，运行 `scripts/install.sh --update` 即可直接受益
- 发生指令冲突时，以官方技能为准，本 skill 只维护本仓库的文件边界

### 3.2 入口是路由器，不是百科

依据 [为什么一个巨大的指令文件会失败](https://walkinglabs.github.io/learn-harness-engineering/zh/lectures/lecture-04-why-one-giant-instruction-file-fails/)：

| 规则 | 数值 |
|---|---|
| 入口 `AGENTS.md` | 不超过 200 行，目标 120 行内，只放每次任务都要用的 |
| 专题文档 `docs/agents/*.md` | 每篇 50–150 行，按需读取；入口索引写明「何时必读」 |
| 行为与架构硬约束 | 不超过 15 条，每条写明违反后果；最关键的顶部写一次、底部重申一次 |
| 可量化质量门禁 | 收敛在 `CONSTRAINTS.md`，由 `constraint-driven-development`（快捷：`$constraints`）维护 |
| 模块专属规则 | 超过 30 行下沉为 `<模块目录>/AGENTS.md` |

### 3.3 工程原则

初始化时，每个项目的入口固定写入 7 条工程原则（不计入 15 条硬约束预算；老项目已有同义规则时保留原文只补缺）：

1. 选能满足当前需求的最简单实现。不做预防性抽象，不加「万一以后用得上」的配置层
2. 系统分层生长：先跑通最小的端到端版本，能跑了再往上加。不因为未来可能的复杂度，拆掉当前能正常工作的东西
3. 组件保持模块化，关注点分离清楚
4. 优先用成熟、有人维护的第三方库。没有特别硬的理由，不自己重写
5. 动手前先查项目已有依赖能做什么，再决定加新包还是自己写
6. 架构决策按长远做，不接受「先凑合用，以后再说」的临时方案
7. 先看成熟产品怎么解决同一个问题，用验证过的模式，不从零发明

## 4. 初始化流程详解

对 agent 说「初始化」或「生成 AGENTS.md」时，按 [references/init.md](../references/init.md) 执行：

1. **判断新老项目**：已有任意 agent 规则文件（`AGENTS.md`、`CLAUDE.md`、`.cursorrules` 等）、业务源码超过 ~20 个或 git 提交超过 ~10 次，即判为老项目。
2. **只读代码收集事实**：依次读清单文件、顶层目录、入口、构建/lint/测试/CI 配置、生成器输出、最多 8 个抽样源码文件、已有规则与 `CONSTRAINTS.md` / `docs/adr/`。
3. **只问代码里读不出来的**（一次最多 5 个），包括是否启用 OpenDesign 原型设计。
4. **拆不拆**：新项目直接拆；老项目先给预估行数再三选一（拆分 / 不拆 / 只补缺），不删除已有 `CLAUDE.md` 等文件。
5. **写入文档与可选 OpenDesign 骨架**：生成 `AGENTS.md` 和 `docs/agents/` 专题文档，其中 `generated-files.md` 记录自动生成物与只读目录；规格、计划、任务清单按 `.scratch/<feature-slug>/` 落盘；若启用 OpenDesign，同步生成 `docs/agents/design-artifacts.md`、`scripts/od-prototype.sh` 与 `.scratch/design/`。
6. **自查与基线验证**：核对行数、硬约束条数、工程原则与「何时必读」；真跑一次验证命令写入 `docs/agents/progress.md`。
7. **自动串联 `constraint-driven-development`**：若根目录尚无 `CONSTRAINTS.md`，直接加载该官方技能引导生成质量门禁契约，并确认 `AGENTS.md` 已索引引用、总行数未超 200 行。

以上所有生成物都以调用时的工作路径为根。多仓聚合工作区只生成根下的一套 `AGENTS.md` + `docs/agents/`；子仓库只放代码改动，不各自生成一套文档。只有用户明确指定时才写进子仓库。

## 5. 安装与更新（强制项目级）

**硬性规定：所有 skills 必须项目级安装到当前工作路径（`.agents/skills/`），禁止全局安装。** 脚本会拒绝 `-g` / `--global` 参数，也禁止在 `harness-workflow-addy` 自身目录内执行，且检测已安装技能时只看当前工作路径、不回退查全局。

### 5.1 前置条件

- Node.js（用于运行 `npx skills`）
- bash
- 网络（访问 npm 与 GitHub）

### 5.2 项目级安装

在工作路径运行：

```bash
cd /path/to/your-project
/path/to/harness-workflow-addy/scripts/install.sh --dry-run   # 先预览命令，不联网
/path/to/harness-workflow-addy/scripts/install.sh
```

技能会安装到当前工作路径的 `.agents/skills/`，并生成 `skills-lock.json`（默认包含 10 个开发周期快捷别名 skill：`spec`、`plan`、`build`、`test`、`constraints`、`review`、`webperf`、`a11y`、`code-simplify`、`ship`；如不需要可加 `--no-aliases`）。默认目标工具为 `codex antigravity`，如需同时装给 Claude Code 或 Cursor：

```bash
cd /path/to/your-project
SKILL_AGENTS="codex antigravity claude-code cursor" /path/to/harness-workflow-addy/scripts/install.sh
```

### 5.3 更新与卸载

```bash
# 在工作路径更新
cd /path/to/your-project
/path/to/harness-workflow-addy/scripts/install.sh --update

# 在工作路径卸载本 skill
npx skills remove harness-workflow-addy
```

## 6. 日常使用速查与多工具触发说明

Addy 原仓库的 10 个 `/` 斜杠命令属于 **Claude Code 插件专属**（`.claude/commands/`），`npx skills add` 不会安装；同时 **Codex 官方已废弃旧版 `.codex/prompts/`**，现统一采用 `.agents/skills/`。因此本 skill 在 `assets/aliases/skills/` 提供了 10 个极薄的项目级短名别名模板（`ALIAS.md`，安装时由 `scripts/install.sh` 在临时目录还原成 `SKILL.md`，避免技能加载器递归扫描出重复技能），按工具这样触发：

- **Codex**：直接用 `$spec`、`$plan`、`$build`、`$test`、`$constraints`、`$review`、`$webperf`、`$a11y`、`$code-simplify`、`$ship`（或 `$<完整技能名>`），也可自然语言由 `using-agent-skills` 路由。
- **Antigravity**：自然语言由 `using-agent-skills` 自动路由，或直接点名短名/完整技能名（注意 `/plan` 是 Antigravity 内置斜杠命令，拆解任务请点名 `plan` 或 `planning-and-task-breakdown`）。
- **Claude Code**：若需原生 `/` 补全菜单，需另通过 Claude Code 插件市场安装；用本项目脚本安装时同样可直接点名短名或完整技能名。

| 场景 | 使用技能 / Codex 快捷触发 |
|---|---|
| 初始化项目 / 拆分过长的 `AGENTS.md` | `harness-workflow-addy`（说「初始化 / 拆分 AGENTS.md」） |
| 需求模糊，需要逐题访谈或打磨想法 | `interview-me`、`idea-refine` |
| 写规格书 / 拆原子任务 | `spec-driven-development`（`$spec`）、`planning-and-task-breakdown`（`$plan`） |
| 制定或更新质量红线契约 | `constraint-driven-development`（`$constraints`） |
| 增量开发 / TDD / 严谨查源 / 自我质疑 | `incremental-implementation`（`$build`）、`test-driven-development`（`$test`）、`source-driven-development`、`doubt-driven-development` |
| 系统化排查 Bug / 浏览器 DevTools 实测 | `debugging-and-error-recovery`、`browser-testing-with-devtools` |
| 代码审查 / 简化 / 安全 / 性能 / 无障碍 | `code-review-and-quality`（`$review`）、`code-simplification`（`$code-simplify`）、`security-and-hardening`、`performance-optimization`（`$webperf`）、`accessibility-engineering`（`$a11y`） |
| Git 工作流 / CI-CD / ADR / 迁移 / 可观测性 / 发布 | `git-workflow-and-versioning`、`ci-cd-and-automation`、`documentation-and-adrs`、`deprecation-and-migration`、`observability-and-instrumentation`、`shipping-and-launch`（`$ship`） |
| 理解代码怎么工作 / 为何这样设计 | `how`、`why`（pstack） |
| 改公共组件前评估影响面 / 去文档 AI 腔 | `blast-radius`、`unslop`（pstack） |
| 评估模块深浅与接缝 / 定期全仓架构巡检并生成 HTML 报告 | `codebase-design`、`improve-codebase-architecture`（Matt；选定候选后切回 Addy 链路） |
| 续接上次任务 / 收工留底 | 说「继续 / 收工」（读写 `docs/agents/progress.md`） |

## 7. 常见问题

**agent 提示某个官方技能未安装**：在工作路径运行 `/path/to/harness-workflow-addy/scripts/install.sh`，工作路径内已装的会自动跳过，只补缺（即使全局装过也需在工作路径内补装）。

**安装脚本最后报「这些技能没装上」**：通常是上游重命名或删减了某个技能。核对 `addyosmani/agent-skills`、`backnotprop/pstack` 或 `mattpocock/skills` 的 `skills/` 目录后，同步更新 `dependencies.txt` 和 `assets/templates/AGENTS.md`。

**项目已有本地自定义技能（如团队自定 Git 规范或交接模板）**：本 skill 保持独立可移植，不硬绑定本地其他目录；可在具体项目的 `AGENTS.md` 中声明以项目规则或自定义技能覆盖。

**技能列表里 `spec` / `plan` / `build` 等短名出现两次**：旧版把别名模板直接放在 `assets/aliases/skills/<name>/SKILL.md`，技能加载器递归扫描时会连同安装结果各识别一次。当前版本已把模板改名为 `ALIAS.md`，安装时只临时还原为 `SKILL.md`；更新到最新版并重新运行 `scripts/install.sh` 即可消除重复。

**检查更新时报 GitHub 限流**：设置环境变量 `GITHUB_TOKEN` 后重试。
