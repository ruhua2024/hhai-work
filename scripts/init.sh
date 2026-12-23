#!/usr/bin/env bash
# hhai-work 一键初始化脚本
# 把「本地记忆系统模板 + 人格 AI 技能」安装到目标仓库的 .claude/ 目录下。
# 用法：bash scripts/init.sh [选项] [目标目录]

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
TEMPLATES_DIR="$REPO_ROOT/templates"

SKILLS="soul,save-memory,spec-solver,yd,add"
FORCE=0
TARGET=""

usage() {
  cat <<EOF
用法: bash scripts/init.sh [选项] [目标目录]

把 hhai-work 的记忆系统模板和技能安装到目标仓库（默认当前目录）。

选项:
  --skills=<列表>   要安装的技能，逗号分隔（默认: soul,save-memory,spec-solver,yd,add）
  --force           覆盖已存在的文件（默认跳过，不覆盖你的记忆）
  -h, --help        显示帮助

示例:
  bash scripts/init.sh                     # 装到当前目录（已有项目或空白项目都行）
  bash scripts/init.sh ~/my-project        # 装到指定目录
  bash scripts/init.sh --skills=soul,save-memory   # 只装核心技能
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --skills=*) SKILLS="${1#*=}"; shift ;;
    --skills)   SKILLS="${2:-}"; shift 2 ;;
    --force)    FORCE=1; shift ;;
    -h|--help)  usage; exit 0 ;;
    -*)         echo "❌ 未知选项: $1" >&2; usage; exit 1 ;;
    *)          TARGET="$1"; shift ;;
  esac
done

if [[ ! -d "$TEMPLATES_DIR" ]]; then
  echo "❌ 找不到模板目录: $TEMPLATES_DIR" >&2
  exit 1
fi

TARGET="${TARGET:-$PWD}"
mkdir -p "$TARGET"
TARGET="$(cd "$TARGET" && pwd)"

echo "📦 安装 hhai-work 到: $TARGET"
echo ""

# 复制单个文件：默认不覆盖已存在文件
copy_file() {
  local src="$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [[ -e "$dst" && $FORCE -eq 0 ]]; then
    echo "⏭  跳过（已存在）: $dst"
    return 0
  fi
  cp "$src" "$dst"
  echo "✅ $dst"
}

# 1) 安装记忆系统模板 → <目标>/.claude/memory/
echo "🧠 安装记忆系统..."
while IFS= read -r -d '' f; do
  rel="${f#"$TEMPLATES_DIR"/memory/}"
  copy_file "$f" "$TARGET/.claude/memory/$rel"
done < <(find "$TEMPLATES_DIR/memory" -type f -print0)

# 确保记忆子目录都存在（哪怕模板里只有 .gitkeep）
for d in archive facts lessons preferences; do
  mkdir -p "$TARGET/.claude/memory/$d"
done

echo ""

# 2) 安装技能 → <目标>/.claude/skills/<技能名>/
echo "🛠  安装技能..."
IFS=',' read -ra SKILL_LIST <<< "$SKILLS"
for skill in "${SKILL_LIST[@]}"; do
  skill="$(echo "$skill" | xargs)"
  [[ -z "$skill" ]] && continue
  src_dir="$TEMPLATES_DIR/skills/$skill"
  if [[ ! -d "$src_dir" ]]; then
    echo "⚠️  未知技能「$skill」（跳过）。可选: $(ls "$TEMPLATES_DIR/skills" | tr '\n' ' ')"
    continue
  fi
  while IFS= read -r -d '' f; do
    rel="${f#"$src_dir"/}"
    copy_file "$f" "$TARGET/.claude/skills/$skill/$rel"
  done < <(find "$src_dir" -type f -print0)
done

echo ""
echo "🎉 安装完成！"
echo ""
echo "接下来："
echo "  1. 打开 .claude/skills/soul/SKILL.md，把「身份卡」改成你自己的人格"
echo "  2. （可选）打开 .claude/memory/extract-rules.md，补充你项目的抽取关键词"
echo "  3. 在 Claude Code 里输入 /soul，开始第一次带记忆的工作"
echo "  4. 干完活喊「存档」（或 /save-memory），把这次会话沉淀下来"
