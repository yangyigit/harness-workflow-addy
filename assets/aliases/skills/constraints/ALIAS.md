---
name: constraints
description: Addy 质量门禁契约快捷入口（对应 /constraints / $constraints）。用于建立或检查根目录 CONSTRAINTS.md 质量底线，转发执行项目级 constraint-driven-development 官方技能。
---

# constraints（快捷别名）

本技能仅做短名转发，不重复定义流程。

1. 读取当前项目目录内的 `.agents/skills/constraint-driven-development/SKILL.md`（若不在该目录，再检查项目内 `.agent/skills/`、`.codex/skills/`、`.claude/skills/`；禁止回退读取全局目录）。
2. 严格按官方 `constraint-driven-development` 的 `SKILL.md` 执行；若与本文件冲突，以官方技能为准。
3. 若当前项目缺少目标官方技能，停止并提示用户在项目根目录运行 `harness-workflow-addy/scripts/install.sh` 补装，不要凭记忆模仿。
