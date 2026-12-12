---
name: ship
description: Addy 生命周期 Ship 阶段快捷入口（对应 /ship / $ship）。用于发布前多维度质量/安全/测试（及前端性能与无障碍）综合验收与上线检查，转发执行项目级 shipping-and-launch 及关联把关技能。
---

# ship（快捷别名）

本技能仅做短名转发，不重复定义流程。

1. 读取当前工作路径（调用技能时的 cwd，不要 cd 进子仓库）内的主技能 `.agents/skills/shipping-and-launch/SKILL.md`（若不在该目录，再查工作路径内 `.agent/skills/`、`.codex/skills/`、`.claude/skills/`；禁止回退读取全局目录）。
2. 对应官方 `/ship` 的多角色发布前把关，按改动范围联动同一工作路径内的官方技能：
   - 核心把关：`.agents/skills/code-review-and-quality/SKILL.md`、`.agents/skills/security-and-hardening/SKILL.md`、`.agents/skills/test-driven-development/SKILL.md`、`.agents/skills/git-workflow-and-versioning/SKILL.md`
   - 涉及前端页面时补充：`.agents/skills/performance-optimization/SKILL.md`、`.agents/skills/accessibility-engineering/SKILL.md`
3. 严格按上述官方 `SKILL.md` 执行；若与本文件冲突，以官方技能为准。
4. 若当前工作路径下缺少目标官方技能，停止并提示用户在工作路径运行 `harness-workflow-addy/scripts/install.sh` 补装，不要凭记忆模仿。

生成的一切文件写到当前工作路径，不写入其下的子仓库；用户明确指定子仓库时除外。
