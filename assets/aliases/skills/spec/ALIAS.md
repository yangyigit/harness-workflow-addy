---
name: spec
description: Addy 生命周期 Define 阶段快捷入口（对应 /spec / $spec）。用于写需求规格书（PRD）与明确边界，转发执行项目级 spec-driven-development 官方技能。
---

# spec（快捷别名）

本技能仅做短名转发，不重复定义流程。

1. 读取当前项目目录内的 `.agents/skills/spec-driven-development/SKILL.md`（若不在该目录，再检查项目内 `.agent/skills/`、`.codex/skills/`、`.claude/skills/`；禁止回退读取全局目录）。
2. 若需求本身高度模糊，可先配合项目内的 `interview-me`（`.agents/skills/interview-me/SKILL.md`）澄清后再写规格。
3. 严格按官方 `spec-driven-development` 的 `SKILL.md` 执行；若与本文件冲突，以官方技能为准。
4. 若当前项目缺少目标官方技能，停止并提示用户在项目根目录运行 `harness-workflow-addy/scripts/install.sh` 补装，不要凭记忆模仿。
