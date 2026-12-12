---
name: review
description: Addy 生命周期 Review 阶段快捷入口（对应 /review / $review）。用于合并前多维度代码审查与安全/质量门禁，转发执行项目级 code-review-and-quality 官方技能（涉及安全边界时联动 security-and-hardening）。
---

# review（快捷别名）

本技能仅做短名转发，不重复定义流程。

1. 读取当前工作路径（调用技能时的 cwd，不要 cd 进子仓库）内的主技能 `.agents/skills/code-review-and-quality/SKILL.md`（若不在该目录，再查工作路径内 `.agent/skills/`、`.codex/skills/`、`.claude/skills/`；禁止回退读取全局目录）。
2. 若改动涉及鉴权、输入校验、敏感数据或信任边界，同时联动 `.agents/skills/security-and-hardening/SKILL.md`。
3. 严格按上述官方 `SKILL.md` 执行；若与本文件冲突，以官方技能为准。
4. 若当前工作路径下缺少目标官方技能，停止并提示用户在工作路径运行 `harness-workflow-addy/scripts/install.sh` 补装，不要凭记忆模仿。

生成的一切文件写到当前工作路径，不写入其下的子仓库；用户明确指定子仓库时除外。
