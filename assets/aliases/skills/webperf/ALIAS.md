---
name: webperf
description: Addy 前端性能审计快捷入口（对应 /webperf / $webperf）。面向浏览器端 Web 应用的 Core Web Vitals、打包体积与渲染性能审计，转发执行项目级 performance-optimization 与 browser-testing-with-devtools 官方技能。
---

# webperf（快捷别名）

本技能仅做短名转发，不重复定义流程。（面向浏览器端 Web 应用；纯后端或 CLI 性能优化请直接调用 `performance-optimization`。）

1. 读取并组合执行当前工作路径（调用技能时的 cwd，不要 cd 进子仓库）内的以下官方技能（若不在 `.agents/skills/`，再查工作路径内 `.agent/skills/`、`.codex/skills/`、`.claude/skills/`；禁止回退读取全局目录）：
   - 主流程：`.agents/skills/performance-optimization/SKILL.md`
   - 浏览器运行时测量：`.agents/skills/browser-testing-with-devtools/SKILL.md`
2. 严格按上述官方 `SKILL.md` 执行（先测量建立基线再优化）；若与本文件冲突，以官方技能为准。
3. 若当前工作路径下缺少目标官方技能，停止并提示用户在工作路径运行 `harness-workflow-addy/scripts/install.sh` 补装，不要凭记忆模仿。

生成的一切文件写到当前工作路径，不写入其下的子仓库；用户明确指定子仓库时除外。
