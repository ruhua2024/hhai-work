#!/usr/bin/env bash
# hhai-work 一键初始化脚本
# 把「本地记忆系统模板 + 人格 AI 技能」安装到目标仓库的 .claude/ 目录下。
# 本脚本只做「逐文件复制」（已存在默认跳过），不执行其他操作。
# 用法：bash scripts/init.sh [选项] [目标目录]

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
TEMPLATES_DIR="$REPO_ROOT/templates"

ALL_SKILLS="soul,save-memory,spec-solver,yd,add"
SKILLS="$ALL_SKILLS"
FORCE=0
DRY_RUN=0
TARGET=""

usage() {
  cat <<EOF
用法: bash scripts/init.sh [选项] [目标目录]

把 hhai-work 的记忆系统模板和技能安装到目标仓库（默认当前目录）。
只做逐文件复制（已存在默认跳过），并写入 .claude/hhai-work.lock.json 版本清单。

选项:
  --skills=<列表>   要安装的技能，逗号分隔（默认: ${ALL_SKILLS}）
  --dry-run         只显示将要做什么，不写入任何文件
  --force           覆盖已存在的文件（默认跳过，不覆盖你的记忆）
  -h, --help        显示帮助

示例:
  bash scripts/init.sh                     # 装到当前目录（已有项目或空白项目都行）
  bash scripts/init.sh ~/my-project        # 装到指定目录
  bash scripts/init.sh --skills=soul,save-memory   # 只装核心技能
  bash scripts/init.sh --dry-run           # 先看看会装什么
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --skills=*) SKILLS="${1#*=}"; shift ;;
    --skills)   SKILLS="${2:-}"; shift 2 ;;
    --dry-run)  DRY_RUN=1; shift ;;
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
if [[ -d "$TARGET" ]]; then
  TARGET="$(cd "$TARGET" && pwd)"
elif [[ $DRY_RUN -eq 0 ]]; then
  mkdir -p "$TARGET"
  TARGET="$(cd "$TARGET" && pwd)"
fi

hash_file() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | awk '{print $1}'
  else
    shasum -a 256 "$1" | awk '{print $1}'
  fi
}

# 记录到版本清单（key → 模板文件的 sha256）
LOCK_ENTRIES=""
record_lock() {
  local src="$1" key="$2"
  local h
  h="$(hash_file "$src")"
  if [[ -z "$LOCK_ENTRIES" ]]; then
    LOCK_ENTRIES="    \"$key\": \"$h\""
  else
    LOCK_ENTRIES="$LOCK_ENTRIES,
    \"$key\": \"$h\""
  fi
}

# 记录本地当前文件的 sha256（localFiles）
LOCAL_ENTRIES=""
record_local() {
  local dst="$1" key="$2"
  local h
  h="$(hash_file "$dst")"
  if [[ -z "$LOCAL_ENTRIES" ]]; then
    LOCAL_ENTRIES="    \"$key\": \"$h\""
  else
    LOCAL_ENTRIES="$LOCAL_ENTRIES,
    \"$key\": \"$h\""
  fi
}

# 复制单个文件：默认不覆盖已存在文件；跳过时给出「内容是否一致」的提示
copy_file() {
  local src="$1" dst="$2" key="$3"
  record_lock "$src" "$key"

  if [[ $DRY_RUN -eq 1 ]]; then
    if [[ -e "$dst" ]]; then
      echo "🔍 [dry-run] 跳过（已存在）: $dst"
    else
      echo "🔍 [dry-run] 将复制: $dst"
    fi
    return 0
  fi

  mkdir -p "$(dirname "$dst")"
  if [[ -e "$dst" && $FORCE -eq 0 ]]; then
    if [[ "$(hash_file "$src")" = "$(hash_file "$dst")" ]]; then
      echo "⏭  跳过（已存在，内容一致）: $dst"
    else
      echo "⏭  跳过（已存在，内容与模板不同 — 请对比差异并问用户是否合并）: $dst"
    fi
    record_local "$dst" "$key"
    return 0
  fi
  cp "$src" "$dst"
  record_local "$dst" "$key"
  echo "✅ $dst"
}

IFS=',' read -ra SKILL_LIST <<< "$SKILLS"

# 同名 / 近似名技能检查：只提示，不自动处理
check_overlap() {
  [[ -d "$TARGET/.claude/skills" ]] || return 0
  local d s
  for d in $(ls "$TARGET/.claude/skills" 2>/dev/null); do
    case ",$SKILLS," in
      *",$d,"*) continue ;;   # 同名技能：走正常的「已存在/覆盖」流程
    esac
    local matched=0
    for s in "${SKILL_LIST[@]}"; do
      [[ -z "$s" ]] && continue
      if [[ "$d" == "$s"* || "$s" == "$d"* ]]; then
        echo "⚠️  发现相似技能: ${d}（模板里是 ${s}）——功能可能重叠，请自行选择保留哪个"
        matched=1
        break
      fi
    done
    if [[ $matched -eq 0 ]]; then
      echo "ℹ️  发现模板外的已有技能: ${d}（如与模板技能功能重叠，请自行选择保留）"
    fi
  done
}

# 模板版本日期（取自模板文件头的 <!-- hhai-work: YYYY-MM-DD --> 标记）
TEMPLATE_VERSION="$(grep -m1 -o 'hhai-work: [0-9-]*' "$TEMPLATES_DIR/memory/MEMORY.md" 2>/dev/null | sed 's/hhai-work: //' || true)"
TEMPLATE_VERSION="${TEMPLATE_VERSION:-unknown}"

echo "📦 安装 hhai-work 到: $TARGET"
[[ $DRY_RUN -eq 1 ]] && echo "🔍 dry-run 模式：只显示将要做的事，不写入任何文件"
echo ""

# 旧布局提示：旧版曾把 extract-rules.md 放在 skills/save-memory/ 下
if [[ -f "$TARGET/.claude/skills/save-memory/extract-rules.md" && ! -f "$TARGET/.claude/memory/extract-rules.md" ]]; then
  echo "⚠️  发现旧布局文件: .claude/skills/save-memory/extract-rules.md（新版应在 .claude/memory/extract-rules.md）"
  echo "    建议先迁移 / 合并到新位置，避免新旧两份规则并存"
  echo ""
fi

# 1) 安装记忆系统模板 → <目标>/.claude/memory/
echo "🧠 安装记忆系统..."
while IFS= read -r -d '' f; do
  rel="${f#"$TEMPLATES_DIR"/memory/}"
  copy_file "$f" "$TARGET/.claude/memory/$rel" "memory/$rel"
done < <(find "$TEMPLATES_DIR/memory" -type f -print0)

# 确保记忆子目录都存在（哪怕模板里只有 .gitkeep）
for d in archive facts lessons preferences; do
  if [[ $DRY_RUN -eq 0 ]]; then
    mkdir -p "$TARGET/.claude/memory/$d"
  fi
done

echo ""

# 2) 安装技能 → <目标>/.claude/skills/<技能名>/
echo "🛠  安装技能..."
check_overlap
for skill in "${SKILL_LIST[@]}"; do
  skill="$(echo "$skill" | xargs)"
  [[ -z "$skill" ]] && continue
  src_dir="$TEMPLATES_DIR/skills/$skill"
  if [[ ! -d "$src_dir" ]]; then
    echo "⚠️  未知技能「${skill}」（跳过）。可选: $(ls "$TEMPLATES_DIR/skills" | tr '\n' ' ')"
    continue
  fi
  while IFS= read -r -d '' f; do
    rel="${f#"$src_dir"/}"
    copy_file "$f" "$TARGET/.claude/skills/$skill/$rel" "skills/$skill/$rel"
  done < <(find "$src_dir" -type f -print0)
done

echo ""

if [[ $DRY_RUN -eq 1 ]]; then
  echo "🔍 dry-run 结束：没有写入任何文件。去掉 --dry-run 再跑一次即可安装。"
  exit 0
fi

# 3) 写入版本清单（更新时可据此对比）
LOCK_FILE="$TARGET/.claude/hhai-work.lock.json"
{
  echo "{"
  echo "  \"template\": \"hhai-work\","
  echo "  \"templateVersion\": \"$TEMPLATE_VERSION\","
  echo "  \"installedAt\": \"$(TZ=Asia/Shanghai date "+%Y-%m-%dT%H:%M:%S%z")\","
  echo "  \"source\": \"scripts/init.sh\","
  echo "  \"skills\": \"$SKILLS\","
  echo "  \"skillOverrides\": {},"
  echo "  \"files\": {"
  echo "$LOCK_ENTRIES"
  echo "  },"
  echo "  \"localFiles\": {"
  echo "$LOCAL_ENTRIES"
  echo "  }"
  echo "}"
} > "$LOCK_FILE"
echo "📝 已写入版本清单: $LOCK_FILE"

echo ""
echo "🎉 安装完成！"
echo ""
echo "接下来："
echo "  0. 如果当前 Claude Code 会话里看不到新技能 → 新开一个会话（或重启 Claude Code）"
echo "  1. 打开 .claude/skills/soul/SKILL.md，把「身份卡」改成你自己的人格（或直接让 AI 专业化）"
echo "  2. （可选）打开 .claude/memory/extract-rules.md，补充你项目的抽取关键词"
echo "  3. 改完人格 / 抽取规则后，刷新 .claude/hhai-work.lock.json 的 localFiles（让 AI 顺手刷新即可）"
echo "  4. 在 Claude Code 里输入 /soul，开始第一次带记忆的工作"
echo "  5. 干完活喊「存档」（或 /save-memory），把这次会话沉淀下来"
