---
name: plan
description: Addy 生命周期 Plan 阶段快捷入口（对应 /plan / $plan）。用于把规格拆解为小而可验证的原子任务，转发执行项目级 planning-and-task-breakdown 官方技能。
---

# plan（快捷别名）

本技能仅做短名转发，不重复定义流程。（在 Antigravity 中注意与内置 `/plan` 斜杠命令区分。）

1. 读取当前项目目录内的 `.agents/skills/planning-and-task-breakdown/SKILL.md`（若不在该目录，再检查项目内 `.agent/skills/`、`.codex/skills/`、`.claude/skills/`；禁止回退读取全局目录）。
2. 严格按官方 `planning-and-task-breakdown` 的 `SKILL.md` 执行；若与本文件冲突，以官方技能为准。
3. 若当前项目缺少目标官方技能，停止并提示用户在项目根目录运行 `harness-workflow-addy/scripts/install.sh` 补装，不要凭记忆模仿。
