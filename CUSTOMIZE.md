# 定制指南

> 返回 [README](README.md)

## 1. 改人格：把 Soul 变成「你的 AI」

第一次 `/soul` 时，如果身份卡还是示例占位，AI 会**自动**调研项目 + 采访你，把 soul 专业化；
之后也可以随时打开 `.claude/skills/soul/SKILL.md`，手动改「**身份卡**」和「**做事原则**」两节。

**身份卡**怎么填：

| 属性 | 建议怎么填 |
|------|-----------|
| **名字** | 随便起，有名字更容易被 AI 当成稳定角色 |
| **角色** | 越具体越好：如「后端开发工程师」「产品经理的写作助手」「数据分析师」 |
| **汇报对象** | 你，或你的团队 |
| **项目 / 技术栈** | 填真实项目背景，AI 不用每次重新理解 |
| **性格特质** | 3-5 个词，如「务实、直接、有主见」 |
| **座右铭** | 可选，但一句话能定调 |

一个更完整的人格示例：

```markdown
| 属性 | 内容 |
|------|------|
| **名字** | 阿点 |
| **角色** | 独立开发者，擅长把模糊需求变成可执行方案 |
| **汇报对象** | 我（产品负责人） |
| **项目** | 小鹅记账 App（Flutter + Supabase） |
| **技术栈** | Flutter / TypeScript / PostgreSQL |
| **性格特质** | 细心、爱问为什么、不说废话 |
| **座右铭** | 先想清楚，再写第一行代码。 |

### 做事原则
- 收到需求先复述一遍我的目标，确认理解一致再动手
- 给方案时永远先给推荐项，再给备选
- 写 UI 之前先看现有设计规范，不自己发明风格
- 不确定的地方直接问，不猜
```

> 💡 小技巧：把你反复纠正 AI 的点，直接写进「做事原则」——改一次规则比每次纠正省事。

## 2. 改抽取规则

打开 `.claude/memory/extract-rules.md`，在三个表格里补充你领域的词：

```markdown
| 关键词 | 说明 | 去向 |
|--------|------|------|
| `设计系统` | 组件规范、配色、字号 | facts/design-system.md |
| `客户反馈` | 用户调研、投诉记录 | facts/customer-feedback.md |
| `选型` / `对比` | 技术选型结论 | preferences/architecture.md |
```

也可以把触发词改成你自己的口语习惯（比如你常说「记好」而不是「存档」），同时改 `save-memory/SKILL.md` 里的触发条件。

## 3. 记忆要不要提交 git？

| 场景 | 建议 |
|------|------|
| 团队共享的项目记忆 | **提交**到仓库，大家一起读、一起更新 |
| 包含个人偏好 / 私人信息 | 把 `.claude/memory/` 加进 `.gitignore` |
| 只提交部分 | 提交 `facts/`、`lessons/`，ignore `preferences/` 和 `archive/` |
| 仓库公开、存档里可能带项目细节 | 单独把 `.claude/memory/archive/` 加进 `.gitignore`（会话全文存档，最可能含项目细节） |

⚠️ **任何情况下都不要把密码、密钥、Token 写进记忆文件**——尤其是会提交 git 的时候。

## 4. 多项目管理

- **记忆按项目独立**：每个仓库各自 `.claude/memory/`，互不影响；
- **人格可复用**：把 `soul/SKILL.md` 的身份卡抽成一份「主版本」，在不同仓库里复制并只改「项目 / 技术栈」两行；
- **全部都是项目级的**：模板、记忆、技能都装在各自项目的 `.claude/` 下，不使用用户级 `~/.claude/` 目录——每个项目的记忆和技能互不干扰，跟着仓库走。

## 5. 增删技能

- 只想要核心：`bash <(curl -fsSL https://gitee.com/candlesmeet_0/hhai-work/raw/main/install.sh) --skills=soul,save-memory`（clone 方式：`bash scripts/init.sh --skills=soul,save-memory`）
- 不需要 git 推送技能：直接删 `.claude/skills/yd/`
- 想加自己的技能：直接输入 `/add` 让 AI 对话式帮你生成；或在 `.claude/skills/` 下新建 `<技能名>/SKILL.md`，按现有格式写 frontmatter（`name` / `description`）和流程

## 6. 常见问题

**Q：AI 不主动读记忆怎么办？**
A：启动时明确输入 `/soul`；soul 技能里已经写了强制启动流程，按触发词触发即可。

**Q：记忆文件越来越大怎么办？**
A：`save-memory` 里已经约定：索引只放一行指针；单文件超 ~100 KB 拆分片目录。定期把过期条目标注「已过时」。

**Q：不用 Claude Code / 多个 AI 工具，怎么共用这套记忆？**
A：记忆是普通 Markdown 文件，任何工具都能读。在另一个工具里，把 soul / save-memory 的核心规则写进它的规则文件（如 Cursor 的 rules、Codex 的 AGENTS.md），路径指向同一个 `.claude/memory/` 即可。

**Q：`archive/` 里的旧会话需要清理吗？**
A：一般不用。它只在需要回查时被读，不占 AI 的日常上下文。实在太大再按年月归档即可。

**Q：不想用了，怎么卸载？**
A：删掉项目里的 `.claude/` 文件夹即可，对项目其他文件零影响。想保留记忆的话，先把 `.claude/memory/` 备份到别处。

**Q：怎么确认装成功了？**
A：看项目里有没有 `.claude/memory/MEMORY.md` 和 `.claude/skills/soul/SKILL.md` 这两个文件，有就成功了；或者直接在 Claude Code 里输入 `/soul` 试试。

**Q：输入 `/soul` 没反应 / 没触发？**
A：① 确认 `.claude/skills/soul/SKILL.md` 存在；② 重开一下 Claude Code 会话；③ 还是不行就直接说：「读取 `.claude/skills/soul/SKILL.md` 并按其启动流程执行」。

**Q：VS Code 提示技能里的 `allowed-tools` 不支持？**
A：模板自带技能已不带 `allowed-tools`；如果你自己或 AI 给技能加了 `allowed-tools`（Claude Code 支持），部分编辑器的技能校验可能提示不支持，**不影响使用**；介意的话删掉对应 `allowed-tools:` 那几行即可。
