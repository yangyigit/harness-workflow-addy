---
name: code-simplify
description: Addy 代码简化快捷入口（对应 /code-simplify / $code-simplify）。用于在保持行为不变前提下清理过度抽象与冗余复杂度，转发执行项目级 code-simplification 官方技能。
---

# code-simplify（快捷别名）

本技能仅做短名转发，不重复定义流程。

1. 读取当前工作路径（调用技能时的 cwd，不要 cd 进子仓库）内的 `.agents/skills/code-simplification/SKILL.md`（若不在该目录，再检查工作路径内 `.agent/skills/`、`.codex/skills/`、`.claude/skills/`；禁止回退读取全局目录）。
2. 严格按官方 `code-simplification` 的 `SKILL.md` 执行；若与本文件冲突，以官方技能为准。
3. 若当前工作路径下缺少目标官方技能，停止并提示用户在工作路径运行 `harness-workflow-addy/scripts/install.sh` 补装，不要凭记忆模仿。

生成的一切文件写到当前工作路径，不写入其下的子仓库；用户明确指定子仓库时除外。
