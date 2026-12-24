# 更新记录

## 2026-12-24

- README 安装 / 更新提示句改为「请用 curl 读取 https://...」
- AI.md 方式 1：补生成 `.claude/hhai-work.lock.json`（记录模板原始 SHA256）、补 4 个 `.gitkeep`、补「当次会话直接读 SKILL.md 执行」的说明；DIARY.md 标注为日记类项目按需参考
- soul：占位判据改为身份卡区块的 `<!-- hhai:placeholder -->` 标记；启动时优先用当前会话已加载的技能列表（不逐个读技能文件）
- save-memory：索引区块 / `current.md` 骨架改为「沿用项目现有结构」，不再强制模板字段
- spec-solver：去掉 `allowed-tools` 绑定；联网搜索 / 网页读取改为泛称（兼容 MCP 等环境工具）
- 更新说明（AI.md D）：无 lock 基线时的处理、近似技能名（yd / yds）合并进已有技能、检查修正旧路径 / 死链
- CUSTOMIZE FAQ：补 `allowed-tools` 在 VS Code 的提示说明
- 模板文件开头加版本标记 `<!-- hhai-work: 2026-12-24 -->`（便于判断本地基于哪版）
- 技能模板统一去掉 `allowed-tools` 绑定
- lock 新增 `skillOverrides`（模板技能 ↔ 本地技能映射）与 `localFiles`（上次安装 / 合并后本地文件 SHA256），`init.sh` 自动写入
- soul 模板加 `<!-- hhai:merge-start -->` / `<!-- hhai:merge-end -->` 人格定制区标记（更新时整段保留）
- AI.md 更新节：补旧布局检查（旧版 `extract-rules.md` 在 `skills/save-memory/` 下）、远端 git 历史对比提示（clone 别用 `--depth 1`）、合并后更新 lock 与版本标记
- save-memory：`MEMORY.md` 没有索引区块时的兜底做法
- CHANGELOG 从 2026-12-24 起维护（更早版本未记录）
- lock 增加 `templateVersion`（取自模板文件头版本标记）；`init.sh` 自动写入
- AI.md：明确「生成 lock = 安装完成标志」；旧布局给「已知旧路径 → 新路径」清单与合并迁移做法；近似技能合并给检查清单；旧版 soul 补 merge 标记的识别办法；MEMORY / current 哈希不一致属正常预期；DIARY.md 普通项目可不下载
- AI.md D 节（老项目 / 深度定制分支）：无基线时「认领版本」清单 + 12-24 前关键内容核对；更新可不跑安装脚本（curl 模板到临时目录逐文件对比）；旧布局迁移后强制 `grep -rn "extract-rules" .claude/` 改引用；本地已有 `allowed-tools` 保留不动；`MEMORY.md` / `current.md` 永不覆盖且不参与合并判断；整篇自定义 soul 的合并方式与 Step 0 悬空引用处理；DIARY.md 只是脚手架（已有规范就跳过）；版本标记落位约定
- 同名技能处置规则（AI.md 方式 1 + 安装后提示 + 本仓库 soul 做事原则）：内容一致沿用；内容不同要说清本地定制版与模板的差异并问用户是否合并；近似名不新增、合并后记 `skillOverrides`；`init.sh` 跳过提示改为「请对比差异并问用户是否合并」
- AI.md 明确 lock 字段含义：`skills` 是本次选择的模板技能集合（安装范围，含同名被跳过的），`files` / `localFiles` 才是文件清单；安装后定制步骤（soul 专业化 / 抽取规则）结束要刷新 `localFiles`
- soul 首次专业化新增「刷新 lock 的 localFiles」步骤；`init.sh` 收尾提示同步
- 时间统一按北京时间：`TZ=Asia/Shanghai date`（AI.md lock `installedAt`、`init.sh`、soul 会话开始时间、save-memory 存档时间戳）
- 公开仓库提醒：`.claude/memory/archive/` 是会话全文存档，可能含项目细节——AI.md 安装后提示 + CUSTOMIZE git 场景表补一行
