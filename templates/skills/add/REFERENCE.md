<!-- hhai-work: 2026-12-24 -->

# 创建 Claude Code Skill 的最佳实践

> 这是 `add` 技能生成新 Skill 时遵循的规范参考。

## 概述

Claude Code 的 Skill 是一个 markdown 文件，用于扩展 Claude 的功能。当你的请求与 Skill 的描述匹配时，Claude 会自动应用相关的 Skills。

## Skill 存放位置

| 位置 | 路径 | 适用范围 |
| --- | --- | --- |
| 企业 | 参见托管设置 | 组织内所有用户 |
| 个人 | `~/.claude/skills/` | 跨所有项目 |
| 项目 | `.claude/skills/` | 当前仓库 |
| 插件 | 与插件捆绑 | 插件用户 |

**优先级**：托管 > 个人 > 项目 > 插件

> 📌 **本仓库约定：一律使用项目级（`.claude/skills/`）**——`add` 技能创建的新 Skill 也放进目标项目的 `.claude/skills/<name>/`，不使用个人级 `~/.claude/skills/`。记忆系统同样放在项目级 `.claude/memory/`。

## 基础结构

### 最小 Skill 结构

```
my-skill/
└── SKILL.md
```

### SKILL.md 文件格式

```markdown
---
name: your-skill-name
description: Brief description of what this Skill does and when to use it
---

# Your Skill Name

## Instructions
Provide clear, step-by-step guidance for Claude.

## Examples
Show concrete examples of using this Skill.
```

## 元数据字段

| 字段 | 必需 | 描述 |
| --- | --- | --- |
| `name` | 是 | Skill 名称，仅小写字母、数字和连字符（最多64字符） |
| `description` | 是 | Skill 功能和何时使用（最多1024字符）**关键：Claude 通过此字段决定是否使用 Skill** |
| `allowed-tools` | 否 | 允许使用的工具列表 |
| `model` | 否 | 使用的模型 |
| `context` | 否 | 设置为 `fork` 在子代理中运行 |
| `agent` | 否 | 配合 `context: fork` 使用的代理类型 |
| `hooks` | 否 | 生命周期钩子 |
| `user-invocable` | 否 | 是否显示在斜杠命令菜单（默认 true） |

## 最佳实践

### 1. 编写有效的描述

**描述是 Claude 决定何时使用 Skill 的关键**。必须回答两个问题：

1. **这个 Skill 做什么？** 列出具体功能
2. **何时使用它？** 包含用户会提到的触发术语

❌ **不好的描述**：
```yaml
description: Helps with documents
```

✅ **好的描述**：
```yaml
description: Extract text and tables from PDF files, fill forms, merge documents. Use when working with PDF files or when the user mentions PDFs, forms, or document extraction.
```

### 2. 使用渐进式披露

将关键信息放在 `SKILL.md` 中，详细文档放在支持文件中：

```
complex-skill/
├── SKILL.md              # 概述和快速开始
├── reference.md          # 详细 API 文档
├── examples.md           # 使用示例
└── scripts/
    └── helper.py         # 实用脚本（执行，不加载）
```

**SKILL.md 引用支持文件**：
```markdown
## Additional resources

- For complete API details, see [reference.md](reference.md)
- For usage examples, see [examples.md](examples.md)

## Utility scripts

Run the helper script to validate input:
```bash
python scripts/helper.py input.txt
```
```

### 3. 限制工具访问

使用 `allowed-tools` 限制 Skill 可用的工具：

```yaml
---
name: reading-files-safely
description: Read files without making changes
allowed-tools:
  - Read
  - Grep
  - Glob
---
```

**适用场景**：
- 只读 Skills
- 功能范围有限的 Skills
- 安全敏感工作流

### 4. 控制可见性

| 设置 | 斜杠菜单 | Skill 工具 | 自动发现 | 用例 |
| --- | --- | --- | --- | --- |
| `user-invocable: true` | 可见 | 允许 | 是 | 用户直接调用 |
| `user-invocable: false` | 隐藏 | 允许 | 是 | Claude 自动使用 |
| `disable-model-invocation: true` | 可见 | 阻止 | 是 | 仅用户手动调用 |

## 示例

### 简单 Skill（单文件）

```
commit-helper/
└── SKILL.md
```

```markdown
---
name: generating-commit-messages
description: Generates clear commit messages from git diffs. Use when writing commit messages or reviewing staged changes.
---

# Generating Commit Messages

## Instructions

1. Run `git diff --staged` to see changes
2. Generate commit message with:
   - Summary under 50 characters
   - Detailed description
   - Affected components

## Best practices

- Use present tense
- Explain what and why, not how
```

### 复杂 Skill（多文件）

```
pdf-processing/
├── SKILL.md
├── FORMS.md
├── REFERENCE.md
└── scripts/
    ├── fill_form.py
    └── validate.py
```

```markdown
---
name: pdf-processing
description: Extract text, fill forms, merge PDFs. Use when working with PDF files, forms, or document extraction. Requires pypdf and pdfplumber packages.
allowed-tools: Read, Bash(python:*)
---

# PDF Processing

## Quick start

Extract text:
```python
import pdfplumber
with pdfplumber.open("doc.pdf") as pdf:
    text = pdf.pages[0].extract_text()
```

For form filling, see [FORMS.md](FORMS.md).
For detailed API reference, see [REFERENCE.md](REFERENCE.md).

## Requirements

Packages must be installed:
```bash
pip install pypdf pdfplumber
```
```

## 常见问题

### Skill 不触发

**原因**：描述不明确

**解决**：在描述中包含具体的触发术语和用户会说的关键词

### Skill 不加载

**检查**：
1. 文件路径正确（`SKILL.md` 区分大小写）
2. YAML 语法正确（第1行开始，无前导空格）
3. 使用 `claude --debug` 查看错误

### 多个 Skills 冲突

**解决**：使用特定的触发术语区分描述

## Skills vs 其他功能

| 功能 | 用途 | 触发方式 |
| --- | --- | --- |
| **Skills** | 给 Claude 专业知识 | Claude 自动选择 |
| **斜杠命令** | 可重用的提示 | 用户输入 `/command` |
| **CLAUDE.md** | 项目范围说明 | 加载到每个对话 |
| **子代理** | 独立上下文执行 | Claude 委托或显式调用 |
| **Hooks** | 事件驱动脚本 | 特定工具事件 |
| **MCP 服务器** | 连接外部工具 | Claude 按需调用 |

## 分发方式

1. **项目 Skills**：提交 `.claude/skills/` 到版本控制
2. **插件**：在插件的 `skills/` 目录中包含 Skills
3. **托管**：管理员通过托管设置组织范围部署

## 总结

创建有效 Skill 的关键要点：

1. **描述要具体**：包含功能和触发术语
2. **渐进式披露**：保持 `SKILL.md` 简洁，详细内容放支持文件
3. **限制工具**：使用 `allowed-tools` 控制访问范围
4. **控制可见性**：根据需求设置 `user-invocable`
5. **测试触发**：确保描述能被 Claude 正确匹配
