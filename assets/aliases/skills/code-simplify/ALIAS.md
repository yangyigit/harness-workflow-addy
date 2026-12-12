---
name: code-simplify
description: Addy 代码简化快捷入口（对应 /code-simplify / $code-simplify）。用于在保持行为不变前提下清理过度抽象与冗余复杂度，转发执行项目级 code-simplification 官方技能。
---

# code-simplify（快捷别名）

本技能仅做短名转发，不重复定义流程。

1. 读取当前项目目录内的 `.agents/skills/code-simplification/SKILL.md`（若不在该目录，再检查项目内 `.agent/skills/`、`.codex/skills/`、`.claude/skills/`；禁止回退读取全局目录）。
2. 严格按官方 `code-simplification` 的 `SKILL.md` 执行；若与本文件冲突，以官方技能为准。
3. 若当前项目缺少目标官方技能，停止并提示用户在项目根目录运行 `harness-workflow-addy/scripts/install.sh` 补装，不要凭记忆模仿。
