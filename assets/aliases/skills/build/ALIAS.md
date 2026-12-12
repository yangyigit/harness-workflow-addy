---
name: build
description: Addy 生命周期 Build 阶段快捷入口（对应 /build / $build）。用于基于已确认规格，以 TDD + 薄垂直切片方式增量实现（支持单步或连续模式），转发执行项目级 incremental-implementation 与 test-driven-development 官方技能。
---

# build（快捷别名）

本技能仅做短名转发，不重复定义流程。

1. 读取并组合执行当前工作路径（调用技能时的 cwd，不要 cd 进子仓库）内的以下官方技能（若不在 `.agents/skills/`，再查工作路径内 `.agent/skills/`、`.codex/skills/`、`.claude/skills/`；禁止回退读取全局目录）：
   - 主流程：`.agents/skills/incremental-implementation/SKILL.md`
   - 必配验证循环：`.agents/skills/test-driven-development/SKILL.md`
2. 若工作路径下存在 `CONSTRAINTS.md`，同时遵守 `.agents/skills/constraint-driven-development/SKILL.md` 的质量门禁；开始前先确认已有规格/计划，无规格时先提示执行 `spec`。
3. 严格按上述官方 `SKILL.md` 执行；若与本文件冲突，以官方技能为准。
4. 若当前工作路径下缺少目标官方技能，停止并提示用户在工作路径运行 `harness-workflow-addy/scripts/install.sh` 补装，不要凭记忆模仿。

生成的一切文件写到当前工作路径，不写入其下的子仓库；用户明确指定子仓库时除外。
