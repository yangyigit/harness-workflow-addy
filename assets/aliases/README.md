# 快捷别名模板

`skills/<name>/ALIAS.md` 是 Codex / Antigravity 的 10 个开发周期短名快捷别名模板。

## 为什么不用 SKILL.md

技能加载器会递归扫描项目 `.agents/skills/` 下的所有 `SKILL.md`。如果模板直接命名为
`SKILL.md`，安装后的目录里会同时存在两份同名技能：

- `.agents/skills/<name>/SKILL.md`（安装结果）
- `.agents/skills/harness-workflow-addy/assets/aliases/skills/<name>/SKILL.md`（模板）

因此模板统一命名为 `ALIAS.md`。`scripts/install.sh` 安装时会先把缺失或内容有变化的模板
复制到临时目录并还原成 `SKILL.md`，再交给 `npx skills add`；安装完成后临时目录自动
删除。已存在且内容一致的同名别名会跳过，符号链接的同名技能不覆盖。

新增或修改别名时，保持 `ALIAS.md` 命名，并同步更新 `scripts/install.sh` 里的 `aliases`
数组与 `assets/templates/AGENTS.md` 的工作流入口。
