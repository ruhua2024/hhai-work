# AI.md · 写给 AI 的使用说明

> 你是 AI（Claude Code 或其他能读写文件的 AI）。
> 你的用户把这份文件给你看，是希望你在他当前的项目里安装、配置、使用 hhai-work——
> 一套「人格 AI + 本地记忆系统」模板（纯 Markdown，没有运行时代码，不增加依赖）。
>
> 📌 本文件与 README 同步维护：AI.md 面向 AI，README 面向人；改了一边记得同步另一边。
>
> 🌐 **获取方式**：如果你的 Read / WebFetch 抓链接被拦（域名校验、安全策略、网络限制），
> 改用 Bash `curl` 获取（Gitee 优先）：
> `curl -fsSL https://gitee.com/candlesmeet_0/hhai-work/raw/main/AI.md`
> （GitHub 备选：`https://raw.githubusercontent.com/ruhua2024/hhai-work/main/AI.md`）

## 你要做什么

按用户意图选一个：

### A. 帮用户安装到当前项目

先用 `pwd` 确认在用户的项目根目录。

> 🌐 **网络说明**：如果用户不能科学上网 / 访问不了 GitHub，**优先用 Gitee**（国内速度也更快）。

**两种方式任选，推荐方式 1（纯数据安装，不用执行下载脚本）：**

#### 方式 1：纯数据安装（推荐）

用 Read / Write 工具把模板文件写进 `.claude/`，或从仓库页面复制。模板只有 10 个纯文本 Markdown 文件
（都在 `templates/` 下）：

```
memory/MEMORY.md
memory/current.md
memory/extract-rules.md
skills/soul/SKILL.md
skills/soul/references/DIARY.md
skills/save-memory/SKILL.md
skills/spec-solver/SKILL.md
skills/yd/SKILL.md
skills/add/SKILL.md
skills/add/REFERENCE.md
```

（其中 `skills/soul/references/DIARY.md` 是给「个人经历档案库 / AI 日记」类项目的参考规范，只是**从零起步的脚手架**；普通项目**可以不下载**、lock 里也不用列它；项目已有自己的日记规范也跳过；不小心装了可以忽略或删掉。）

按需逐个拉取（不依赖 unzip / tar）：

- **Gitee**（优先）：`https://gitee.com/candlesmeet_0/hhai-work/raw/main/templates/<文件>`
- **GitHub**：`https://raw.githubusercontent.com/ruhua2024/hhai-work/main/templates/<文件>`

如果 Read / WebFetch 被拦，直接 `curl` 逐文件拉取（bash / zsh 都能跑，已存在就跳过）：

```bash
BASE=https://gitee.com/candlesmeet_0/hhai-work/raw/main/templates
for f in \
  memory/MEMORY.md \
  memory/current.md \
  memory/extract-rules.md \
  skills/soul/SKILL.md \
  skills/soul/references/DIARY.md \
  skills/save-memory/SKILL.md \
  skills/spec-solver/SKILL.md \
  skills/yd/SKILL.md \
  skills/add/SKILL.md \
  skills/add/REFERENCE.md
do
  mkdir -p ".claude/$(dirname "$f")"
  if [ ! -e ".claude/$f" ]; then curl -fsSL "$BASE/$f" -o ".claude/$f"; else echo "skip: $f"; fi
done
mkdir -p .claude/memory/archive .claude/memory/facts .claude/memory/lessons .claude/memory/preferences
touch .claude/memory/archive/.gitkeep .claude/memory/facts/.gitkeep .claude/memory/lessons/.gitkeep .claude/memory/preferences/.gitkeep
```

如果已经下载 / 解压了仓库压缩包，用幂等命令复制（**不覆盖已有文件**）：

```bash
mkdir -p .claude/memory/archive .claude/memory/facts .claude/memory/lessons .claude/memory/preferences
cp -rn templates/memory/. .claude/memory/
cp -rn templates/skills/. .claude/skills/
```

（`archive/`、`facts/`、`lessons/`、`preferences/` 是空目录：git 不跟踪空目录，所以 `mkdir -p` 后要顺手 `touch` 一个 `.gitkeep`，否则提交推送后这 4 个目录会消失。）

**同名技能怎么处理**（`.claude/skills/<技能名>/` 已存在时默认不覆盖，但**不要只说一句「跳过」就完事**）：

- 内容与模板**一致**：直接沿用
- 内容与模板**不同**（本地定制版）：告诉用户「已跳过：本地已有同名技能，内容与模板不同」，顺手对比说清差异（本地改了哪些 / 模板多了什么），再问用户**要不要把模板的新改进合并进来**——用户同意才合并（以本地文件为底，参考下面 D 节的合并清单），不要擅自覆盖
- 名称不同、功能高度相似（如本地的 `yds` vs 模板的 `yd`）：**不新增模板技能**，同样说明差异并问用户是否合并，合并后在 lock 的 `skillOverrides` 记映射（`{"yd": "yds"}`）

下载完后顺手生成版本清单 `.claude/hhai-work.lock.json`（以后更新对比用），写好这几个字段：

- `templateVersion`：模板版本日期（取自模板文件头的 `<!-- hhai-work: YYYY-MM-DD -->`）
- `skills`：本次选择的**模板技能集合**（方式 1 默认 `soul,save-memory,spec-solver,yd,add`），表示「安装范围」——同名已存在、被跳过没实际写入的也照列
- `files`：**模板原始文件**的 SHA256（刚下载的 `.claude/<文件>` 就是模板原样；如果某个文件已存在被跳过，就用临时目录按上面地址另拉一份模板来算，**不要用本地被改过的文件**）
- `localFiles`：`.claude/` 下**当前文件**的 SHA256（安装完直接对 `.claude/<文件>` 算）
- `skillOverrides`：模板技能名 → 本地实际技能名的映射，默认 `{}`（例如项目里已有 `yds`、把模板 `yd` 合并进去了，就写 `{"yd": "yds"}`）

`skills` 和 `files` 的关系：`skills` 是「要装哪些模板技能」（安装范围），`files` / `localFiles` 才是**文件清单**——只列 `.claude/` 里实际存在、纳入本模板管理的文件（从没装的如普通项目的 `DIARY.md`、未知技能不用列；同名已存在被跳过但本地文件还在的，照列——`files` 记模板原始 hash、`localFiles` 记本地当前 hash，两者不同就说明本地被定制过）。

（`shasum -a 256 <文件>`，Linux 用 `sha256sum`）写成如下格式：

```json
{
  "template": "hhai-work",
  "templateVersion": "2026-12-24",
  "installedAt": "2026-12-23T22:39:13+0800",
  "source": "AI.md 方式 1",
  "skills": "soul,save-memory,spec-solver,yd,add",
  "skillOverrides": {},
  "files": {
    "memory/MEMORY.md": "<模板原始文件的完整 SHA256>",
    "memory/current.md": "<...>",
    "skills/soul/SKILL.md": "<...>"
  },
  "localFiles": {
    "memory/MEMORY.md": "<.claude/ 下当前文件的完整 SHA256>",
    "memory/current.md": "<...>",
    "skills/soul/SKILL.md": "<...>"
  }
}
```

（`files` / `localFiles` 要把实际安装的文件**都列出**——普通项目跳过 DIARY.md 就不用列它；`installedAt` 用当前时间，格式 `YYYY-MM-DDTHH:MM:SS+0800`，统一按北京时间算：`TZ=Asia/Shanghai date "+%Y-%m-%dT%H:%M:%S%z"`（容器 / 服务器是 UTC 时别直接 `date`，否则差 8 小时）；所有 hash 都必须写**完整** 64 位 SHA256，不能省略。）

（安装后的定制步骤——soul 专业化、定制抽取规则——会改动 `skills/soul/SKILL.md`、`memory/extract-rules.md`。**定制结束后要刷新 lock 的 `localFiles`**（只重算被改文件的 SHA256，见下面 B 节），否则下次更新会把正常定制误判成「本地被篡改」、看不出是定制。）

✅ **安装完成的标志**：`.claude/hhai-work.lock.json` 已生成（方式 1 没生成就不算装完，补上）。

#### 方式 2：一行命令安装（脚本）

```bash
# Gitee（国内 / 访问不了 GitHub 时优先用这个）
curl -fsSL https://gitee.com/candlesmeet_0/hhai-work/raw/main/install.sh | bash

# GitHub
curl -fsSL https://raw.githubusercontent.com/ruhua2024/hhai-work/main/install.sh | bash

# 只装核心技能（人格 + 记忆）
bash <(curl -fsSL https://gitee.com/candlesmeet_0/hhai-work/raw/main/install.sh) --skills=soul,save-memory
```

> 🔎 **脚本可审查**：`install.sh` 只做「按 Gitee → GitHub 顺序下载仓库压缩包并调用 `scripts/init.sh`」；
> `scripts/init.sh` 只做「逐文件复制到 `.claude/`（已存在跳过）」，不执行其他操作，可加 `--dry-run` 先看会做什么。
> 固定链接（用 `curl` 拉下来先读一遍再执行）：
> - `https://gitee.com/candlesmeet_0/hhai-work/raw/main/scripts/init.sh`
> - `https://gitee.com/candlesmeet_0/hhai-work/raw/main/install.sh`
> （GitHub 版把域名换成 `raw.githubusercontent.com/ruhua2024/hhai-work/main/` 即可）

#### 安装后

项目里会多出：

- `.claude/memory/` — 记忆系统：`MEMORY.md`（索引）/ `current.md`（当前会话）/ `extract-rules.md`（抽取规则）/ `archive/` / `facts/` / `lessons/` / `preferences/`
- `.claude/skills/` — 5 个技能：`soul` / `save-memory` / `spec-solver` / `yd` / `add`
- `.claude/hhai-work.lock.json` — 版本清单：模板版本（`templateVersion`）、模板原始 SHA256（`files`）、本地当前 SHA256（`localFiles`）、技能映射（`skillOverrides`）+ 时间（以后更新对比用；方式 1、方式 2 都会生成）
- 模板文件开头带版本标记 `<!-- hhai-work: YYYY-MM-DD -->`（方便一眼看出本地基于哪版；落位约定：带 frontmatter 的技能文件放在 `---` 之后第一行，其他 Markdown 放文件第一行）

需要告诉用户的事：

- **新技能要新开会话才能看到**：Claude Code 在会话启动时加载技能列表——提醒用户**新开一个会话（或重启 Claude Code）**再输入 `/soul`
- **当次会话怎么用**：如果用户装完就想在**本次会话**里用起来，直接读 `.claude/skills/<名字>/SKILL.md`，照着里面的流程执行即可；斜杠命令和自动触发要新会话才生效
- **`.claude/` 与 git**：用 `git check-ignore .claude` 看看是否被忽略——忽略 = 记忆/人格仅本地保留；没忽略 = 会随仓库提交（团队共享）。公开 / 共享仓库要提醒一句：`.claude/memory/archive/` 是会话全文存档，可能包含项目细节，是否把它（或整个 `.claude/memory/`）加进 `.gitignore` 交给用户决定（CUSTOMIZE.md 有场景表）。**默认不要擅自改用户的 `.gitignore`**，把现状告诉用户即可
- **不覆盖**：默认不覆盖已存在的文件（要覆盖才加 `--force`）；已有同名但内容不同的文件会提示「内容与模板不同 — 如需对比请手动 diff」；发现模板外 / 名称近似的已有技能会提示「可能功能重叠，请自行选择保留哪个」——**同名技能内容不同时别只报「已跳过」**，要按上文「同名技能怎么处理」说清差异并问用户是否合并
- **关于 `allowed-tools`**：新版模板技能都**不再绑定 `allowed-tools`**（想限制工具可在自己项目里自行添加）；本地技能已有的 `allowed-tools` 绑定**保留不动**，不要主动删

### B. 完成 soul 专业化（安装后第一次）

读取 `.claude/skills/soul/SKILL.md`。看「👤 身份卡」区块里有没有 `<!-- hhai:placeholder -->` 标记（有 = 还是占位模板），有则按 soul 里的「🎯 首次专业化」执行：

1. **自主调研项目**：读 README / 目录结构 / 配置文件 / 核心代码，弄清项目是干什么的、技术栈、你该承担什么角色
2. **采访式对话**（一次问 1-2 个，能用 AskUserQuestion 就用）：名字、角色、性格和说话风格、做事原则 / 禁忌
3. **写回 soul**：把结果写入 `.claude/skills/soul/SKILL.md` 的身份卡和做事原则，删掉占位示例和 `<!-- hhai:placeholder -->` 标记
4. **顺手定制抽取规则**：打开 `.claude/memory/extract-rules.md`，根据调研到的项目技术栈，把三个表格里的示例关键词换成本项目相关的初始关键词（把「（补充你的领域关键词）」这类占位替掉）
5. **刷新 lock 的 `localFiles`**：定制改了 `skills/soul/SKILL.md`、`memory/extract-rules.md`（及你可能改过的其他文件），把它们的 SHA256 更新到 `.claude/hhai-work.lock.json` 的 `localFiles`——不刷新的话下次更新会误判成「本地被篡改」/看不出是定制
6. 告诉用户「soul 已完成专业化」并展示新人格

### C. 日常使用

| 技能 | 触发 | 作用 |
|------|------|------|
| `soul` | `/soul`、「启动」 | 人格入口：读 `MEMORY.md` → `current.md` → 最新 `archive`，汇报状态，等指令 |
| `save-memory` | `/save-memory`、「存档」「保存记忆」「记一下」 | 全量归档到 `archive/` + 增量抽取到 `facts/` / `lessons/` / `preferences/` + 更新索引 + 重置 `current.md` |
| `spec-solver` | `/spec-solver` | 大需求 / 大问题：需求分析（EARS）→ 方案文档（`docs/spec-solver/`）→ 任务清单 → 用户确认后再执行 |
| `yd` | `/yd`、「提交」「推送」 | 先确认当前目录；有子仓库先推子仓库再推主仓库；`git pull` → `git add` → 中文提交信息 → `git push` |
| `add` | `/add`、「创建技能」 | 对话式创建新技能（写进当前项目 `.claude/skills/<名字>/`） |

典型会话流程：`/soul` → 对话干活 → 大问题 `/spec-solver` → 搞定 `/yd` → 结束前 `/save-memory`。

### D. 更新

hhai-work 有新版本时，由**你来完成更新**：

1. 更新前先摸清本地基线（**不一定非要跑安装脚本**：也可以直接把远端 `templates/` 用 curl 下到临时目录逐文件对比；跑安装命令只是帮忙补新增文件）：
   - **没有 `.claude/hhai-work.lock.json`（无基线）**：先如实告诉用户「无 lock 基线，只能人工逐个对比」，再用这几条「认领版本」：
     - 文件头有 `<!-- hhai-work: YYYY-MM-DD -->` → 新模板（2026-12-24 起，版本日期见标记）
     - `extract-rules.md` 在 `.claude/memory/` → 新布局；在 `.claude/skills/save-memory/` → 旧布局
     - 技能 frontmatter 有 `allowed-tools` → 旧版（去掉绑定之前）
     - soul 里没有 `<!-- hhai:merge-start -->` → 旧版 soul 或整篇自定义 soul
     再结合 [CHANGELOG.md](CHANGELOG.md) 了解改动；如果是 12-24 之前的旧版，重点检查后来才补进模板的关键内容本地有没有（凭据不入文档、拍板事项人话汇报、save-memory 沿用项目结构等），逐条核对后合并
   - **旧布局检查**（已知旧路径 → 新路径）：
     - `.claude/skills/save-memory/extract-rules.md` → `.claude/memory/extract-rules.md`
     发现旧路径有文件时：先把它移到新位置（`git mv` 或复制），再与新版模板合并（**保留项目定制的关键词**，不要直接删旧文件让脚本补一份通用模板）；移动后**强制 `grep -rn "extract-rules" .claude/`**，把引用它的地方一起改（如 save-memory/SKILL.md 里的裸文件名）；迁移完在 lock 里记录
   - 先列出本地 `.claude/skills/` 已有技能：如果发现**同名或近似名**技能（名称 / 描述高度相似，比如模板 `yd` vs 本项目的 `yds`）——**不要新增模板技能**，把模板里的新改进合并进已有技能，并把映射记进 lock 的 `skillOverrides`（如 `{"yd": "yds"}`），在汇报里说明。
     合并近似技能检查清单：
     1. 以本地技能文件为底——保留项目定制段、特有流程、触发词
     2. 把模板里的新增改进并入对应章节，删掉重复内容
     3. 顺手修掉旧路径 / 旧机器路径 / 旧仓库名
     4. 更新文件头版本标记，记 `skillOverrides`
   - 本地已有的 `allowed-tools` 绑定：**保留不动**，不要主动删（可能是项目特性，比如绑定了自己的 MCP 工具）
2. **自己合并已有文件的更新**（安装脚本不会覆盖已存在文件）：
   - `.claude/hhai-work.lock.json` 里：`files` 是**上次安装的模板原始 SHA256**，和远端 `templates/` 新模板比对 → 看模板改了哪些文件；`localFiles` 是上次安装 / 合并后**本地文件的 SHA256**，和 `.claude/` 当前文件比对 → 看那次之后用户有没有再改过（不一致 = 被定制过，典型：`soul/SKILL.md`、`extract-rules.md`），合并时要保留用户内容
   - `memory/MEMORY.md`、`memory/current.md` 是项目持续使用的记忆：**永不覆盖、也不参与合并判断**（hash 和 lock 不一致属**正常预期**）；lock 里即使列了它们，也只当安装基线看
   - 从远端获取 `templates/` 下的模板文件（下载仓库压缩包，或按需用 raw 地址读取）；远端是 git 仓库，需要看某个文件的改动历史时，全量 clone（**不要 `--depth 1`**），用 `git log -- templates/<文件>` 找本地旧版对应的 commit 做三方对比
   - 与项目 `.claude/` 下的同名文件逐个对比，把模板里的**新改动**合并进来
   - **必须保留用户的定制**：
     - `soul/SKILL.md`：`<!-- hhai:merge-start -->` 与 `<!-- hhai:merge-end -->` 之间是用户人格定制区，**整段保留本地内容**，只合并标记之外的改动。本地旧版没有这些标记时：按「身份卡 / 性格与做事方式 / 做事原则」区块识别并保留，并顺手补上标记——`<!-- hhai:merge-start -->` 放在身份卡（或自定义人格区）标题上一行，`<!-- hhai:merge-end -->` 放在自定义内容末尾（通常是「记忆系统」章节之前）
     - **本地 soul 整篇都是自写、和模板骨架零重合时**：整篇当作人格 / 自定义区包进 merge 标记，只把模板的启动流程（Step 0-3）作为外来块并入；并注意改写 Step 0 的「首次专业化」引用——已专业化的项目没有占位标记，那段不会触发，留着是悬空引用，删掉或改成已专业化说明
     - `.claude/memory/` 下的记忆永远不改
     - `.claude/memory/MEMORY.md` / `current.md` 如果项目已有自己的结构（区块名、字段不同），**沿用项目现有结构**，不要用模板字段覆盖
   - 更新时顺手检查并修正明显的旧路径 / 死链（旧机器路径、已改名的路径）
   - **合并完更新 lock 和版本标记**：把 `templateVersion` / `files` 换成新模板的值、`localFiles` 换成合并后本地文件的 SHA256、`skillOverrides` 保持 / 更新映射，并把被合并文件头的 `<!-- hhai-work: YYYY-MM-DD -->` 更新为远端模板的日期
   - 合并完向用户说明：改了哪些文件、合并了什么
3. 这次的更新内容可以参考 [CHANGELOG.md](CHANGELOG.md)
4. 不确定的地方先问用户；不要删除用户文件；`--force` 必须先征得用户同意

## 规则（必须遵守）

- 所有东西都是**项目级**的：只在当前项目的 `.claude/` 下操作，不要碰用户级 `~/.claude/`
- 记忆、技能、模板都是纯文本 Markdown；索引文件（`MEMORY.md`）只放一行一条的指针，正文放 `archive/` 或分片
- 不要把密码、密钥、Token、数据库连接串写进记忆文件或方案文档
- 用户已经有同名文件时**不覆盖**（除非用户明确要求 `--force`）
- **兼容边界**：技能格式（`.claude/skills/` + SKILL.md frontmatter）是 Claude Code 规范；
  其他 AI 工具下至少可以安装并使用记忆系统（`.claude/memory/` 纯 Markdown），技能需手动适配到各自规则文件

## 给人看的文档（如需了解背景）

- [README.md](README.md) — 理念、快速开始、常见使用方法、更新
- [CONCEPTS.md](CONCEPTS.md) — 核心概念
- [DESIGN.md](DESIGN.md) — 设计说明
- [CUSTOMIZE.md](CUSTOMIZE.md) — 定制指南
- [BEGINNER.md](BEGINNER.md) — 新手准备：打开终端、装 Claude Code、接入 DeepSeek
