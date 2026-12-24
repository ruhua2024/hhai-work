---
name: yd
description: 提交并推送当前仓库的所有修改到远端。先检查当前目录，有子仓库（submodule）时先推子仓库、再推主仓库。当用户说"提交"、"推送"、"提交推送"、"推送到远端"时触发，使用中文提交信息。
---

<!-- hhai-work: 2026-12-24 -->

# yd - Git 提交与推送

## 触发词

- 「提交」「推送」「提交推送」「推送到远端」「所有修改推送」
- `/yd`

## 执行步骤

### 1. 确认当前位置（强制）

```bash
pwd
git rev-parse --show-toplevel
```

> **【强制要求】** 每次 `git status` 前，必须先确认自己**在哪个目录、哪个仓库**，避免在错误目录下操作。
>
> 如果 `git rev-parse --show-superproject-working-tree` 有输出，说明当前在**子仓库**里——
> 先弄明白用户要推的是子仓库还是整套（一般顺序：先推子仓库，再回主仓库推）。

### 2. 检查有没有子仓库

```bash
git submodule status
```

- **有输出**（项目里有子仓库）→ 先做「2.1 推子仓库」，再回主仓库做「3. 推主仓库」
- **没输出**（没有子仓库）→ 直接去「3. 推主仓库」

#### 2.1 推送子仓库

对 `git submodule status` 列出的每个子仓库，进入它的目录操作：

```bash
cd <子仓库目录>
pwd                                  # 确认确实在子仓库里
git remote -v                        # 有远端才需要 pull / push
git pull                             # 有远端且当前分支有 upstream 时
git status --short
git add -A
git commit -m "docs: 简要描述"         # 没有改动就不用提交
git push                             # 首次推送用 git push -u origin <当前分支>
```

- 子仓库**没有改动** → 跳过提交/推送，继续下一个
- 子仓库**没有配置远端** → 跳过 pull / push，不要硬推
- ⚠️ 子仓库和主仓库是**两个独立的 git 仓库**：进子仓库必须先 `cd` + `pwd` 确认

### 3. 推送主仓库

```bash
cd <主仓库根目录>
pwd                                  # 确认回到主仓库
git remote -v
git status --short
```

- **有远端** → `git pull`（无 upstream 可跳过，等第 4 步首次推送时加 `-u`）
- **没有远端** → 跳过 `git pull`，第 4 步会提示用户配置远端

### 4. 查看并提交修改

```bash
git add -A                           # 有子仓库时，会把子仓库的新提交指针一起带上
git commit -m "feat: 简要描述"
```

### 5. 推送到远端

```bash
git push
```

- **首次推送**（提示没有 upstream）→ 改用：

  ```bash
  git push -u origin "$(git branch --show-current)"
  ```

- **没有配置远端**（第 3 步 `git remote -v` 为空）→ 不执行 push，明确告诉用户：
  先配置远端 `git remote add origin <仓库地址>`，再重新运行 `/yd`（或直接 `git push -u origin main`）

## 提交信息规范

中文 + Conventional Commits 前缀：

- `feat` 新功能
- `fix` 修复
- `docs` 文档
- `refactor` 重构
- `chore` 依赖 / 配置

```
feat: 简短描述

- 详细变更点1
- 详细变更点2
```

## 注意事项

- 🧭 **先看清在哪**：每次切换目录、执行 git 前先 `pwd`；子仓库 / 主仓库别搞混
- 📦 **顺序**：有子仓库时**先推子仓库，再推主仓库**（主仓库提交时会带上子仓库指针）
- 🔐 **推送前扫一眼暂存区**：确认没有把密钥、`.env`、临时文件提交上去
- ❌ 不要用 `git add -f` 强行提交被 `.gitignore` 忽略的文件
- ❌ 不要对共享分支使用 `git push --force`
- 提交信息要写明**改了什么**，不要一句「update」带过
- 如果 `git pull` 出现冲突，先解决冲突再继续，不要强行推送
