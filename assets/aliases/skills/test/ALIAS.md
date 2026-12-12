---
name: test
description: Addy 生命周期 Verify 阶段快捷入口（对应 /test / $test）。用于 TDD 测试验证、修 Bug 时的复现证明（Prove-It）及浏览器实测，转发执行项目级 test-driven-development、debugging-and-error-recovery 与 browser-testing-with-devtools 官方技能。
---

# test（快捷别名）

本技能仅做短名转发，不重复定义流程。

1. 读取当前项目目录内的主技能 `.agents/skills/test-driven-development/SKILL.md`（若不在该目录，再查项目内 `.agent/skills/`、`.codex/skills/`、`.claude/skills/`；禁止回退读取全局目录）。
2. 按场景联动同项目内的官方技能：
   - 修 Bug / 排查失败测试（先写复现失败测试再修复）：联动 `.agents/skills/debugging-and-error-recovery/SKILL.md`
   - 涉及前端页面渲染、控制台或网络验证：联动 `.agents/skills/browser-testing-with-devtools/SKILL.md`
3. 严格按上述官方 `SKILL.md` 执行；若与本文件冲突，以官方技能为准。
4. 若当前项目缺少目标官方技能，停止并提示用户在项目根目录运行 `harness-workflow-addy/scripts/install.sh` 补装，不要凭记忆模仿。
