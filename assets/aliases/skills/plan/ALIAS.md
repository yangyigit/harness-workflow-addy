---
name: plan
description: Addy 生命周期 Plan 阶段快捷入口（对应 /plan / $plan）。用于把规格拆解为小而可验证的原子任务，转发执行项目级 planning-and-task-breakdown 官方技能。
---

# plan（快捷别名）

本技能仅做短名转发，不重复定义流程。（在 Antigravity 中注意与内置 `/plan` 斜杠命令区分。）

1. 读取当前工作路径（调用技能时的 cwd，不要 cd 进子仓库）内的 `.agents/skills/planning-and-task-breakdown/SKILL.md`（若不在该目录，再检查工作路径内 `.agent/skills/`、`.codex/skills/`、`.claude/skills/`；禁止回退读取全局目录）。
2. 严格按官方 `planning-and-task-breakdown` 的 `SKILL.md` 执行；若与本文件冲突，以官方技能为准。
3. 若当前工作路径下缺少目标官方技能，停止并提示用户在工作路径运行 `harness-workflow-addy/scripts/install.sh` 补装，不要凭记忆模仿。

生成的一切文件写到当前工作路径，不写入其下的子仓库；用户明确指定子仓库时除外。
