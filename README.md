# hhai-work · 黑黑 AI work

> 以我的猫「黑黑」命名：一套让人格 AI + 本地记忆系统进入你每一个仓库的开源模板。
>
> 👶 **第一次用 Claude Code？** 先看 [BEGINNER.md](BEGINNER.md)：怎么打开终端、怎么用 npm 装 Claude Code、怎么接入 DeepSeek。

## 为什么会有这个仓库

现在大多数 AI 都是**对话式**的（GPT、豆包……），你问一句、它答一句，本质上更像浏览器搜索——**只能解决「信息检索」问题**：能帮你查资料、给建议，但它进不了你的工作里，也记不住你的事。

真要让 AI **进入你的工作、帮你解决问题、提升效率**，缺的不是更强的模型，而是三样东西：

### 1. 仓库 —— 先把工作放进文件夹

- **仓库就是一个文件夹**——你电脑上的一个普通文件夹，没那么多玄学。
- **Git 是给文件夹加「版本控制」的工具**——就像打游戏时的「存档」：干了什么、改了什么都能存一下，搞砸了还能回退。这绝对很有帮助，不会让你一团乱。
- **GitHub / Gitee 是代码的「云盘」**——你电脑上的数据可能会删，把它存在云盘里，随时可以恢复，这就很好理解了。
- **不懂的地方，直接问 AI 就好。**
- 最重要的是：**这个文件夹、这个仓库在你电脑上，所有记忆文件也都在你电脑上。** 跟这个项目有关的东西都放在这个文件夹里面，每个文件夹只管这个项目需要做什么。哪家 AI 好用就换哪家，随时可以切换 AI 供应商，记忆带得走（怎么切换？看 [BEGINNER.md](BEGINNER.md) 的 CC Switch 一节）。

### 2. 记忆系统 —— 记忆应该在你自己手里

- 每次新开对话就失忆，之前的背景、决策、踩过的坑全没了；
- 记忆存在 AI 厂商的服务器里，你无法掌握、无法迁移、换个工具就归零；
- 我们希望记忆是 **本地的一组 Markdown 文件**：看得见、改得动、跟着仓库走、随时可迁移。

### 3. AI 的专业化 —— 人格 + 背景需求说清楚

模型厂商提供的是**泛化能力很强的 AI**。但如果你不把需求背景、问题背景、它要承担什么角色说清楚，它再强也帮不上忙。
就像你说现在 AI 是一个很强的博士生，但你想让它干嘛，自己都说不清楚，那它能帮你解决什么问题呢？

所以我们给 AI 两样东西：
- **人格（Soul）**：一张身份卡，明确它是谁、负责什么、用什么方式做事；
- **方法（spec-solver）**：一套把需求背景、验收标准写清楚再动手的流程。

#### 两个很朴素的例子

**例一：你是一个摄影师**，有很多照片需要处理。
让 AI 帮你写点代码，在电脑上建一个文件夹叫「照片处理压缩」——批量压缩照片，或者加个水印、改个尺寸、按日期重命名，都很好实现。

**例二：你想建立自己的 AI 记忆系统。**
建一个文件夹叫「我自己的记忆」，让 AI 随时帮你往里写：今天做了什么、学到了什么、喜欢怎么沟通。日子久了，这就是你自己的、带得走的记忆。
（这个仓库，就是把这件事做成了一套现成的模板。）

## 这个仓库做什么

| 作用 | 说明 |
|------|------|
| 🧩 **给已有项目引入人格 AI + 本地记忆** | 一条命令把记忆模板和技能装进任意仓库的 `.claude/` 目录 |
| 🌱 **从空白仓库起步也可以** | 新建目录直接运行脚本，就是一个带人格和记忆的 AI 工作区 |

它不是什么：
- ❌ 不是框架、不是 SDK，**没有任何运行时代码**，不增加项目依赖；
- ✅ 只是 `.claude/` 下的一组 **Markdown 技能 + 记忆模板**，任何能读文件的 AI 都能用；
- 🎯 优先面向 **Claude Code**（`.claude/skills` + `.claude/memory`）完整支持：技能自动发现、`/soul` 等斜杠命令；其他 AI 工具（Cursor、Codex 等）至少可以用同一套记忆系统（纯 Markdown 文件），技能需手动把规则写进各自的规则文件——详见 [CUSTOMIZE.md](CUSTOMIZE.md)。

## 开始之前

你只需要两样东西：

- ✅ 一个**项目文件夹**（已有项目、或新建一个空文件夹都行）
- ✅ 装好的 **Claude Code**

还没装 Claude Code？看 [BEGINNER.md](BEGINNER.md)：怎么打开终端、怎么用 npm 装 Claude Code、怎么接入 DeepSeek。

放心：安装只会在你的项目里新建一个 `.claude/` 文件夹，**不会修改你的代码，也不会覆盖已有文件**。

## 快速开始

### 让 AI 帮你装

1. 把**你的项目文件夹**拖进 VS Code
2. 按 `Command + J`（Windows 是 `Ctrl + J`）呼出终端
3. 输入 `claude` 回车，进入 Claude Code
4. 把下面这句话发给 AI：

```text
请用 curl 读取 https://gitee.com/candlesmeet_0/hhai-work/raw/main/AI.md ，按里面说的帮我安装并使用 hhai-work。（GitHub 版：https://raw.githubusercontent.com/ruhua2024/hhai-work/main/AI.md ）
```

`AI.md` 是专门写给 AI 看的说明（安装命令、首次专业化、日常用法、规则），它会照着自己做。
如果它读不了链接，把 `AI.md` 的内容直接复制给它也可以。

> 还没装 VS Code / Claude Code？先看 [BEGINNER.md](BEGINNER.md)。

### 装好之后

打开你的项目文件夹，进入 Claude Code，把下面这句话发给 AI：

```text
完整阅读我的项目、理解我的项目要干什么，然后把 `.claude/skills/soul/SKILL.md` 的身份卡改写成适合这个项目的人格。
```

> 💡 装好后如果当前 Claude Code 会话里看不到新技能，**新开一个会话**（或重启 Claude Code）即可。

## 常见使用方法

日常就是这 6 步：

```
打开终端 → 启动 Claude Code 会话 → /soul → 开始对话解决问题
                                          ├── 碰到大问题 → /spec-solver
                                          ├── 搞定 → /yd 提交推送
                                          └── 准备结束 → /save-memory 存档
```

1. **打开一个终端的 Claude Code 会话**
   在项目目录下执行 `claude`，进入会话。

2. **先输入 `/soul`** —— 启动人格
   AI 会按顺序读 `MEMORY.md` → `current.md` → 最新 `archive`，汇报当前状态和待办，然后等待你下指令。
   （第一次会先采访你几个问题 + 自动调研你的项目，完成 soul 专业化）

3. **开始对话，解决问题**
   正常聊需求、改代码就行。过程中新学到的知识 AI 会随手记到 `current.md`。

4. **碰到大的问题，就输入 `/spec-solver`**
   需求分析 → 调研代码 → 方案文档（含 EARS 验收标准、Mermaid 图、任务清单）→ 你确认后才动手。

5. **事情搞定后，输入 `/yd` 提交推送**
   自动 `git pull` → `git add` → 中文提交信息 → `git push`（有子仓库时先推子仓库，再推主仓库）。

6. **准备结束会话前，输入 `/save-memory`** —— 存档本次会话
   全量写入 `archive/` + 增量抽取到 `facts/` / `lessons/` / `preferences/` + 重置 `current.md`。
   下次新开会话再 `/soul`，记忆就接上了。

> 想固化你自己的常用操作 → 输入 `/add`，AI 会对话式地问清需求，帮你生成一个新技能。
>
> 🎙️ 如果想用语音跟 Claude Code 对话——推荐**豆包输入法**，说话直接变成文字，比打字快。

## 更新

hhai-work 有新版本时，打开你的项目文件夹，进入 Claude Code，把下面这句话发给 AI：

```text
请用 curl 读取 https://gitee.com/candlesmeet_0/hhai-work/raw/main/AI.md 的「D. 更新」说明，帮我更新本项目的 hhai-work。（GitHub 版：https://raw.githubusercontent.com/ruhua2024/hhai-work/main/AI.md ）
```

更新时会发生什么：

- ✅ **新版本新增的文件会自动补上**（比如多了一个新技能或新参考文件）
- ✅ **已有模板文件的新改进由 AI 合并**：AI 会对比远端 `templates/` 和项目 `.claude/`，把模板的新改动合并进来
- ✅ **你的记忆和 soul 人格永远不会被改**（AI 合并时会明确保留）
- ⚠️ 不要自己加 `--force`——会连你的定制一起覆盖

所以可以随时放心地更新：AI 只会合并模板的更新，不会动你的记忆和人格。

每次更新改了什么，见 [CHANGELOG.md](CHANGELOG.md)。

## 进一步了解

- [CONCEPTS.md](CONCEPTS.md) —— 核心概念：记忆系统分层、人格（Soul）、spec-solver、add 固化技能
- [DESIGN.md](DESIGN.md) —— 设计说明：为什么是本地 Markdown、为什么索引只放一行指针、抽取规则为什么可定制
- [CUSTOMIZE.md](CUSTOMIZE.md) —— 定制指南：改人格、改抽取规则、记忆要不要提交 git、多项目管理、增删技能、常见问题
- [BEGINNER.md](BEGINNER.md) —— 新手准备：怎么打开终端、怎么用 npm 装 Claude Code、怎么接入 DeepSeek
- [AI.md](AI.md) —— 写给 AI 的使用说明：让 AI 自己读、自己装、自己用
- [CHANGELOG.md](CHANGELOG.md) —— 更新记录

## 目录结构

```
hhai-work/
├── README.md                  # 你在读的这个
├── CONCEPTS.md                # 核心概念
├── DESIGN.md                  # 设计说明
├── CUSTOMIZE.md               # 定制指南
├── BEGINNER.md                # 新手准备：打开终端、装 Claude Code、接入 DeepSeek
├── AI.md                      # 写给 AI 的使用说明（让 AI 自己读、自己装）
├── CHANGELOG.md               # 更新记录
├── install.sh                 # 远程一行命令安装入口
├── templates/
│   ├── memory/                # 记忆系统模板（装到 .claude/memory/）
│   │   ├── MEMORY.md          # 入口索引（纯索引，一行一条指针）
│   │   ├── current.md         # 当前会话记忆
│   │   ├── extract-rules.md   # 抽取规则
│   │   ├── archive/           # 历史会话全文
│   │   ├── facts/             # 技术事实
│   │   ├── lessons/           # 经验教训
│   │   └── preferences/       # 用户偏好
│   └── skills/                # 技能模板（装到 .claude/skills/）
│       ├── soul/              # 人格 AI 入口：启动自动加载记忆
│       ├── save-memory/       # 存档：归档 + 增量抽取
│       ├── spec-solver/       # 需求分析 → 方案文档 → 任务清单
│       ├── yd/                # 通用 git 提交推送
│       └── add/               # 对话式创建新技能（把常用操作固化成技能）
└── scripts/
    ├── init.sh                # 一键安装脚本
    └── smoke-test.sh          # 冒烟测试（验证模板完整性与安装脚本）
```

## 联系

邮箱：ruhua@candlesmeet.com

## License

[MIT](LICENSE)

— 献给黑黑和贴贴，我的两个大宝贝猫咪 🐱
