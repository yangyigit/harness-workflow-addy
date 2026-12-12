# 设计工件：OpenDesign

<!-- 何时读：用户明确要求设计探索或原型设计时。init 时项目用 OpenDesign 才生成；把 <workspace> 换成工作路径 basename（如 iot-ai）。 -->

所有原型放在一个 OpenDesign 项目里：`.scratch/design/`，按 feature 分子目录。它不是 `spec-driven-development`（快捷：`$spec`）的默认产出。颜色、字体、组件 token 以 `design/DESIGN.md` 为准；项目没有这份规范时，改成自己的 token 来源并删掉这半句。

## 触发

- 只有用户明确要求设计探索或原型设计时，才在 `.scratch/design/` 下建 feature 目录。
- `spec-driven-development` 默认只写规格文档；没有设计需求时不要建空目录。
- 这里的「设计」指 OpenDesign 的设计探索产物（HTML、图片、设计说明），不直接当生产代码使用。

## 位置与结构

```text
.scratch/design/                 # OpenDesign project root（baseDir）
├── index.html                   # 总览卡片墙，唯一入口
├── README.md                    # project 名与 id、feature 清单、导出方式
├── <feature>/                   # 一个 feature 一条流程，自包含
│   ├── index.html               # 页面；多页面时本层做页内导航
│   ├── CONTEXT.md               # 范围、页面清单、状态
│   ├── <page>.html
│   └── assets/
└── _references/<feature>/       # 参考图，不进 feature 包
```

- 唯一真源：`.scratch/design/`。不在别处复制第二份。
- 该目录就是 OpenDesign project 的 `baseDir`，也是 project root。
- 每个 feature 目录自包含：`assets/` 跟随页面，引用不越出本目录。`archive?root=<feature>` 只打包该目录，引用 `../` 的文件会丢。
- 不设共享目录。跨 feature 统一的只有 `design/DESIGN.md` 里的 token，人工对齐。
- 参考图放 `_references/<feature>/`；下划线开头，不当 feature 处理。
- 历史快照 / 旧导出放 `.scratch/exports/_archive/`，不进 OpenDesign 文件树。
- 目录里不放 `DESIGN-MANIFEST.json`、`DESIGN-HANDOFF.md`，打包时由 archive 自动生成。
- 导出产物放 `.scratch/exports/`，在 baseDir 之外，避免污染 OpenDesign 文件树。

## 命名

- `name`：`<workspace>/prototypes`，一个工作路径只保留一个；多 checkout 时加 `-main`、`-wt2` 等后缀。
- `<workspace>` 是工作路径 basename；目录改名时同步替换，不要改成绝对路径。
- feature 目录名：ASCII slug，与对应规格里的 feature 名称保持一致。
- 同一 feature 的多个设计方向放同一目录的不同文件或子目录，不再开新项目。
- 对话：每个 feature 一条（`od conversation new <projectId> --title <feature>`），开场先读该目录的 `CONTEXT.md`。
- 对话只做到线程级隔离，不能限制文件范围；跨 feature 改动靠 `CONTEXT.md` 和人工确认约束。

## README 与 CONTEXT

- `.scratch/design/README.md` 必须记录：project name 与 id、入口、feature 清单（名称 / 页面数 / 状态 / spec 路径）、导出命令。`scripts/od-prototype.sh` 直接从这里读 project id。
- 每个 `.scratch/design/<feature>/CONTEXT.md` 必须记录：入口、状态、spec 路径、实现目标、范围、页面清单。

## 规格与任务引用

有设计时，在对应的 spec（由 `spec-driven-development` 产出）里增加：

```md
## Design

- 入口：`.scratch/design/<feature>/index.html`
- 项目：`<workspace>/prototypes`（id: `<project-id>`）
- 状态：exploring
```

- 任务计划中统一用项目根相对路径 `.scratch/design/<feature>/index.html` 引用，不写 `../` 相对路径。
- 没有设计时不要加空的 `## Design`。
- 规格文档按 Addy 官方技能默认位置维护，不搬进设计目录。

## 本机工具（macOS）

- 桌面 App：`/Applications/Open Design.app`。用 CLI 之前 App 必须开着。
- PATH 上的 `od` 是 macOS 自带的 `/usr/bin/od`（八进制转储），不是 OpenDesign。
- OpenDesign 的 CLI 在 App 包里：`daemon-cli.mjs`，用系统 Node 运行。
- App 自带的 `vela` CLI 只管登录、团队项目和资源同步，不管本地项目导入。
- CLI 要连 App 内置的 daemon。端口每次启动随机分配，必须设 `OD_DAEMON_URL`。

```bash
OD_NS="$HOME/Library/Application Support/Open Design/namespaces/release-stable"
OD_PID=$(node -p 'require(process.argv[1]).pid' "$OD_NS/data/diagnostics/daemon-health.json")
OD_PORT=$(lsof -nP -a -p "$OD_PID" -iTCP -sTCP:LISTEN | awk 'NR==2{n=split($9,a,":");print a[n]}')
export OD_DAEMON_URL="http://127.0.0.1:$OD_PORT"
odcli(){ node "/Applications/Open Design.app/Contents/Resources/app/prebundled/daemon/daemon-cli.mjs" "$@"; }
odcli project list
```

## 创建与导入

```bash
mkdir -p .scratch/design
odcli project list                     # 查重；folder import 不防重
odcli project import-folder .scratch/design --name "<workspace>/prototypes" --json
```

- 只导入根目录 `.scratch/design`，不要逐个 feature 导入。
- 记下返回的 project id，写进 `.scratch/design/README.md`。
- 默认 name 是文件夹名 `design`，所以必须显式指定 `--name`。
- 优先用 `import-folder`：它把 `baseDir` 固定到 `.scratch/design/`。
- 不要用 MCP `create_project` 代替：它不绑定 `baseDir`，生成文件会落在 OpenDesign 管理目录，不在 `.scratch`。
- **导入会被桌面授权校验拦下**（`desktop import token rejected`，reason `token missing`）。必须指向 App 的 **daemon** sidecar，desktop / web 的 socket 不管用：

```bash
export OD_SIDECAR_CLIENT_ENDPOINT=$(node -e '
const c=require("crypto"), os=require("os"), p=require("path");
const uid=process.getuid();
const key=["channel=stable","namespace=release-stable","source=packaged","mode=runtime","app=daemon"].join("\n");
const d=c.createHash("sha256").update(`${uid}\n${key}`).digest("hex").slice(0,32);
console.log(p.join(os.tmpdir(), `od-sidecar-${uid}`, `${d}.sock`));')
```

- 只有导入需要这个通道；导出和打包不需要。换通道（beta 等）时改 `channel`、`namespace`。

## 导出

`scripts/od-prototype.sh` 由本模板复制到项目，子命令：

- `page <feature>/<file> --format html|pdf|image|pptx`：单页导出，默认输出 `.scratch/exports/<feature>/`。底层 `od export`，html 会把相对引用的 CSS / 图片内联。
- `feature <feature>`：打包单个 feature 目录，输出 `.scratch/exports/<feature>.zip`。底层 `GET /api/projects/<id>/archive?root=<feature>`，zip 根内自动附带 `DESIGN-HANDOFF.md`、`DESIGN-MANIFEST.json`。
- `all`：打包整个 `.scratch/design/`，输出 `.scratch/exports/prototypes.zip`，包含 `_references/`。
- `list`：列出 feature 目录与页面数。
- `check`：检查每个 feature 是否有 `index.html`、是否引用目录外资源。

脚本自己发现 daemon 端口；project id 从 `.scratch/design/README.md` 的 `- id：\`...\`` 读。改 project 或重建项目后先更新这一行。

## 生命周期

- `exploring`：可以频繁修改。
- `decided`：决定后更新 `CONTEXT.md`、根 `README.md` 和 spec。
- `promoted`：需要跟代码同生命周期或团队展示时，导出到目标目录或团队文档；`.scratch` 保留真源或链接，不双写。
- `archived`：feature 归档时删掉 `.scratch/design/<feature>/` 和 `_references/<feature>/`，同步删根 launcher 的卡片与 README 行。

## 版本化与禁止

- 根目录是 git 仓库时，按项目 `.gitignore` 决定 `.scratch/` 是否入库；若不入库，需要长期留存时及时导出。
- 不依赖 OpenDesign 内部历史作为唯一记录。
- 不把 OpenDesign 产物直接当生产代码。
- 不在 `.scratch/design/` 之外复制第二份真源；需要展示时导出，不双写。
- 不把单个页面拆成独立 OpenDesign 项目。
