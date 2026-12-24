# 更新记录

## 2026-12-24

- README 安装 / 更新提示句改为「请用 curl 读取 https://...」
- AI.md 方式 1：补生成 `.claude/hhai-work.lock.json`（记录模板原始 SHA256）、补 4 个 `.gitkeep`、补「当次会话直接读 SKILL.md 执行」的说明；DIARY.md 标注为日记类项目按需参考
- soul：占位判据改为身份卡区块的 `<!-- hhai:placeholder -->` 标记；启动时优先用当前会话已加载的技能列表（不逐个读技能文件）
- save-memory：索引区块 / `current.md` 骨架改为「沿用项目现有结构」，不再强制模板字段
- spec-solver：去掉 `allowed-tools` 绑定；联网搜索 / 网页读取改为泛称（兼容 MCP 等环境工具）
- 更新说明（AI.md D）：无 lock 基线时的处理、近似技能名（yd / yds）合并进已有技能、检查修正旧路径 / 死链
- CUSTOMIZE FAQ：补 `allowed-tools` 在 VS Code 的提示说明
