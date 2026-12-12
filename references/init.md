# 初始化与 AGENTS.md 拆分

依据：入口文件是路由器，不是百科。`AGENTS.md` 控制在 50-200 行，只放每次任务都要用的内容。专题文档每篇 50-150 行，按需读取。全局硬约束不超过 15 条，重要的放在顶部和底部，别埋在中间。
来源：https://walkinglabs.github.io/learn-harness-engineering/zh/lectures/lecture-04-why-one-giant-instruction-file-fails/

## 0. 产物根：当前工作路径

本流程生成的所有文件都以**调用时的工作路径**（`$PWD`）为根：

- `AGENTS.md`、`CONSTRAINTS.md`、`docs/agents/`、`docs/adr/`、`tasks/`、`spec/`、`SPEC*.md`、`.scratch/design/`、`scripts/od-prototype.sh` 全部放在工作路径下
- 工作路径本身不是 git 仓库、下面是多个独立仓库时，仍以工作路径为根；不要逐个进入子仓库生成 `AGENTS.md` 或 `docs/agents/`
- 子仓库只放代码改动。进入子仓库读代码或跑命令后回到工作路径继续写文档
- 只有用户明确要求写进某个子仓库时，才把产物写进去；已有同名产物不回写、不覆盖，先问用户
- 后续检查行数、跑验证、更新 `docs/agents/progress.md`，都相对工作路径执行

## 1. 判断新老项目

满足任意一条就算**老项目**：
- 已有 `AGENTS.md`、`CLAUDE.md`、`.cursorrules`、`.cursor/rules/`、`.github/copilot-instructions.md` 之一
- 业务源码文件超过约 20 个（不算依赖、构建产物和锁文件）
- git 提交超过约 10 次

都不满足就是**新项目**。判断结果用一句话告诉我，我可以纠正。

| | 新项目 | 老项目 |
|---|---|---|
| 是否拆分 | 直接拆，不问 | 先问，见第 3 节 |
| 信息来源 | 现有代码 + 问我 | 读代码为主，问我为辅 |
| 已有规则文件 | — | 合并进来，不删除 |

## 2. 读代码（只读，不改）

按下面的顺序收集事实，每条都记下来源路径。用 `rg --files`、`git log --oneline | head`、直接读配置文件就够了，不写扫描脚本。

1. 清单文件：`package.json`、`pnpm-workspace.yaml`、`pyproject.toml`、`go.mod`、`pom.xml`、`Cargo.toml` 等。从中拿到语言、框架和版本、关键依赖、脚本命令
2. 目录结构：看顶层两层目录，得出模块划分；monorepo / 多仓聚合工作区要列出每个包或子仓库
3. 入口：`main.*`、`index.*`、`App.*`、路由文件、服务启动文件
4. 配置：构建（vite、webpack、tsconfig）、lint 和格式化（eslint、prettier、ruff）、测试（vitest、jest、pytest）、CI（`.github/workflows` 等）、环境文件。环境文件只记文件名，不读密钥
5. 抽样代码：每类最多 1 个，总共不超过 8 个。比如一个页面或接口、一个 store 或 service、一个组件或模型、一个测试、一个工具函数。目的是提炼项目里真实的命名和写法
6. 已有规则：README、`CONTRIBUTING`、第 1 节列出的 agent 规则文件、`CONSTRAINTS.md`、`docs/adr/`

读完以后，只问**代码里读不出来的**，一次最多 5 个。比如：
- 用一句话说，项目是做什么的、给谁用
- 验证命令是不是 `xxx`（列出我推断的）
- 有没有绝对不能碰的目录或做法
- 代码里两种写法并存时，以哪种为准
- 读代码没看到 OpenDesign 时，问一句是否启用 OpenDesign 原型设计

不知道的标「待确认」，不要编。

## 3. 老项目：先问拆不拆

读完代码后，先给出预估再问：

> 这是老项目（已有 CLAUDE.md，约 180 个源文件）。按读到的内容，写成单个 AGENTS.md 大约 260 行。怎么处理？
> 1. 拆分：入口 AGENTS.md + docs/agents/ 专题文档（推荐）
> 2. 不拆：单个 AGENTS.md，压到 200 行内，细节只留链接
> 3. 只补缺：保留现有 AGENTS.md，只追加缺的章节

- 已有 `AGENTS.md` 的，动手前先给我看差异摘要
- 已有 `CLAUDE.md` 等文件的，把内容合并进来，原文件保留。可以建议把 `CLAUDE.md` 改成一行 `@AGENTS.md` 引用，但由我决定
- 预估不超过 120 行的老项目，也照样问，但推荐项改成「不拆」

## 4. 拆分结构

```text
AGENTS.md                     入口，≤200 行，目标 120 行内
CONSTRAINTS.md                质量门禁契约（第 8 节由 constraint-driven-development 生成）
docs/agents/
├── project.md                项目介绍：做什么、给谁用、核心流程
├── architecture.md           架构与模块：职责、依赖方向、数据流、边界
├── stack.md                  技术栈：框架、版本、关键依赖、用法要点
├── conventions.md            规范：命名、目录、写法、错误处理、测试、提交
├── commands.md               命令：安装、开发、构建、测试、lint、发布
├── progress.md               当前任务、基线、待办、交接
└── design-artifacts.md       可选：OpenDesign 设计稿约定，项目用 OpenDesign 时才建
<模块目录>/AGENTS.md           可选：仅当该模块有 >30 行独有规则且用户同意，50-150 行
```

- 以上全部相对工作路径。多仓聚合工作区只生成工作路径根下的一套文档，不在每个子仓库各生成一套
- 模块规则优先写进根 `docs/agents/architecture.md` 的对应章节；确实需要就近读取时才在子仓库根放 `AGENTS.md`，并先征得用户同意
- 架构决策写进 `docs/adr/`，由 Addy 的 `documentation-and-adrs` 维护。init 时不主动创建；读到已有的，在 `project.md` 里链接过去
- 规格与任务计划遵循 Addy 官方技能默认路径，init 时不主动创建 `.scratch/<feature>/` 或 `GLOSSARY.md`
- 某篇专题不到 20 行，就并进入口或相邻的专题，不要硬拆
- 某篇超过 150 行，按子主题再拆，比如 `conventions-api.md`、`conventions-ui.md`
- 某个模块有独有规则且超过 30 行，下沉为该目录下的 `AGENTS.md`（Codex / Antigravity 等工具会就近读取）
- 拿不准放哪时：每次任务都用的，放入口；某类任务才用的，放专题；某个目录才用的，放模块 `AGENTS.md`；可量化质量门禁放 `CONSTRAINTS.md`；基本用不上的，不写

新项目代码还很少时，专题里大部分章节会是空的。那就只建入口和 `conventions.md`、`commands.md`、`progress.md`，其余等代码长出来再拆。入口的文档索引只列已存在的文件。

## 5. 入口 AGENTS.md 写什么

顺序固定，模板见 `assets/templates/AGENTS.md`：

1. **项目概览**：两三句话，说清是什么、技术栈、仓库形态
2. **快速命令**：安装、开发、测试、完成前必跑，各一行
3. **硬约束**：不超过 15 条，每条一句话并写明违反后果。只放行为和架构上真会出事的；可量化质量门禁（覆盖率、禁压制规则等）交给 `CONSTRAINTS.md`
4. **工程原则**：模板里的 7 条原样写入，不计入硬约束条数。老项目已有同义规则的（比如「禁止为模式而模式化」），保留项目原文，只补缺的，并在差异摘要里列出哪几条是新补的。项目规则比原则更严时（比如引入新包要先讨论），以项目规则为准
5. **模块地图**：每个模块一行，写路径和一句话职责
6. **文档索引**：每篇专题一行（含 `CONSTRAINTS.md`），写路径、内容、**何时必读**
7. **工作流入口**：模板里的精简入口原样写入（汇总 `using-agent-skills`、Addy 6 阶段核心命令/技能以及 pstack / Matt 补位技能）。代码规范只写在 `AGENTS.md`、`CONSTRAINTS.md` 和 `docs/agents/conventions.md` 里，不额外重复维护同类规范文件。`dependencies.txt` 增删技能时，同步改这一节

   设计稿：读代码时没看到 OpenDesign（`.scratch/design/`、`scripts/od-prototype.sh`）的，在第 2 节的提问里问一句用不用。用就按 `assets/templates/design-artifacts.md` 生成 `docs/agents/design-artifacts.md`，把 `<workspace>` 换成工作路径 basename；同时把 `assets/templates/od-prototype.sh` 复制到 `scripts/od-prototype.sh` 并 `chmod +x`（已有同名文件先问，不覆盖），再建 `.scratch/design/` 骨架（根 `index.html` 卡片墙、根 `README.md`、每个已有原型一个 `<feature>/` 目录），按文档里的「创建与导入」导入一次并把 project id 回填 README。不用就不生成，删掉文档索引里 `design-artifacts.md` 那一行和工作流入口里的设计探索行，不指向不存在的文件
8. **底部重申**：把最关键的 2-3 条硬约束再写一遍，防止埋在中间被忽略

不放进入口：超过 10 行的代码块、工具手册、历史事故经过、只有某个模块才用的规则。

## 6. 专题文档写什么

每篇开头用一行写明「何时读」。内容要求：
- 结论带证据路径，比如：状态管理用 Pinia setup store（`src/stores/user.ts`）
- 规范要写成可检查的句子，比如：接口函数统一放在 `src/api/<模块>.ts`，返回 `Promise<Result<T>>`。不要写「保持代码整洁」这种话
- 规则分三级：**必须**（违反会出错）、**优先**（默认这么做）、**参考**（了解即可）
- 推断出来但还没确认的，标「待确认」

各篇的重点：
- `project.md`：业务目标、用户角色、3-5 条核心流程，架构决策链接到 `docs/adr/`
- `architecture.md`：模块表（路径、职责、依赖谁、被谁依赖），分层和依赖方向，1-2 条关键数据流，不能跨越的边界
- `stack.md`：框架与版本表，每个关键依赖的用途和在本项目中的用法约定，不要引入的替代库
- `conventions.md`：命名、目录、组件或函数写法、错误处理、日志、测试的位置和命名、提交信息格式
- `commands.md`：每条命令的作用、前置条件、大致耗时，以及哪条是「完成前必跑」

## 7. 完成检查

写完后自查，并把结果报告给我：
- [ ] 用 `wc -l AGENTS.md docs/agents/*.md` 确认入口不超过 200 行、专题不超过 150 行
- [ ] 硬约束不超过 15 条，最关键的既在顶部，也在底部重申
- [ ] 7 条工程原则都在入口里（原样写入，或由项目已有的同义规则覆盖）
- [ ] 入口里每篇专题都写了「何时必读」
- [ ] 验证命令真跑过一次，结果写进 `docs/agents/progress.md` 的「基线」。如果是红的，说明是基线问题
- [ ] 所有「待确认」都列出来：逐条问我，或一次列完让我挑

最后给我一份摘要：生成了哪些文件、各多少行、还有哪些待确认。然后进入第 8 节。

## 8. 接着运行 `constraint-driven-development`

init 的最后一步，不再单独问要不要做。原因：`CONSTRAINTS.md` 是 `addyosmani/agent-skills` 质量门禁的核心契约，与 `AGENTS.md` 中的行为/架构硬约束分层互补。

1. 先检查：工作路径下已有 `CONSTRAINTS.md`，说明已配置，跳过本节并告诉我一声即可
2. 仅按 `SKILL.md` 第 2 节的项目级路径查找 `constraint-driven-development/SKILL.md`（不回退读全局目录）。找不到就说明未做项目级安装，问我要不要在工作路径运行 `scripts/install.sh`，装完再继续
3. 读完它的 `SKILL.md`，按它的流程引导我确认测试、覆盖率、lint、类型检查、禁止压制（如 `@ts-ignore` / `eslint-disable`）等可量化质量底线，并在工作路径根下生成 `CONSTRAINTS.md`
4. 确认 `AGENTS.md` 的文档索引里已包含 `CONSTRAINTS.md` 的引用（何时必读：每次改代码、跑验证与提交前）
5. 结束后重新 `wc -l AGENTS.md`，确认入口仍不超过 200 行；超了提示 `split`

官方技能的步骤和本 skill 冲突时，以 `constraint-driven-development` 为准。本 skill 只负责上面第 1、4、5 条里本仓库的衔接约定。
