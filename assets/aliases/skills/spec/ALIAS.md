---
name: spec
description: Addy 生命周期 Define 阶段快捷入口（对应 /spec / $spec）。用于写需求规格书（PRD）与明确边界，转发执行项目级 spec-driven-development 官方技能。
---

# spec（快捷别名）

本技能仅做短名转发，不重复定义流程。

1. 读取当前工作路径（调用技能时的 cwd，不要 cd 进子仓库）内的 `.agents/skills/spec-driven-development/SKILL.md`（若不在该目录，再检查工作路径内 `.agent/skills/`、`.codex/skills/`、`.claude/skills/`；禁止回退读取全局目录）。
2. 若需求本身高度模糊，可先配合同一工作路径内的 `interview-me`（`.agents/skills/interview-me/SKILL.md`）澄清后再写规格。
3. 步骤与内容严格按官方 `spec-driven-development` 的 `SKILL.md` 执行；本文件只覆盖默认落盘路径，不改变步骤。
4. 若当前工作路径下缺少目标官方技能，停止并提示用户在工作路径运行 `harness-workflow-addy/scripts/install.sh` 补装，不要凭记忆模仿。

产物路径按 `harness-workflow-addy` 的文件分工：规格写到当前工作路径的 `.scratch/<feature-slug>/spec.md`，不用 Addy 默认的 `spec/SPEC-*.md`。其他文件写到当前工作路径，不写入其下的子仓库；用户明确指定子仓库时除外。
