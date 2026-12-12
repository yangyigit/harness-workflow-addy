---
name: a11y
description: Addy 无障碍审计快捷入口（对应 /a11y / $a11y）。用于 WCAG 2.2 AA 自动化冒烟与浏览器实测/人工核查，转发执行项目级 accessibility-engineering 与 browser-testing-with-devtools 官方技能。
---

# a11y（快捷别名）

本技能仅做短名转发，不重复定义流程。

1. 读取当前项目目录内的主技能 `.agents/skills/accessibility-engineering/SKILL.md`（若不在该目录，再查项目内 `.agent/skills/`、`.codex/skills/`、`.claude/skills/`；禁止回退读取全局目录）。
2. 进行页面 DOM、焦点流、键盘导航与对比度实测时，联动 `.agents/skills/browser-testing-with-devtools/SKILL.md`。
3. 严格按上述官方 `SKILL.md` 执行；若与本文件冲突，以官方技能为准。
4. 若当前项目缺少目标官方技能，停止并提示用户在项目根目录运行 `harness-workflow-addy/scripts/install.sh` 补装，不要凭记忆模仿。
