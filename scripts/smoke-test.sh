#!/usr/bin/env bash
# hhai-work 冒烟测试
# 验证：模板完整、SKILL.md frontmatter 合法、init.sh 可安装、重复跑不覆盖、--skills 生效
# 用法：bash scripts/smoke-test.sh

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEMPLATES_DIR="$ROOT_DIR/templates"

PASS=0
FAIL=0
pass() { PASS=$((PASS + 1)); echo "✅ $1"; }
fail() { FAIL=$((FAIL + 1)); echo "❌ $1"; }

TMP_TARGET="$(mktemp -d)"
TMP_SKILLS="$(mktemp -d)"
TMP_DRY="$(mktemp -d)"
cleanup() { rm -rf "$TMP_TARGET" "$TMP_SKILLS" "$TMP_DRY"; }
trap cleanup EXIT

echo "== 1. 模板文件齐全 =="
for f in memory/MEMORY.md memory/current.md memory/extract-rules.md \
         skills/soul/SKILL.md skills/soul/references/DIARY.md skills/save-memory/SKILL.md \
         skills/spec-solver/SKILL.md skills/yd/SKILL.md \
         skills/add/SKILL.md skills/add/REFERENCE.md; do
  if [ -f "$TEMPLATES_DIR/$f" ]; then pass "模板存在: $f"; else fail "模板缺失: $f"; fi
done
for d in archive facts lessons preferences; do
  if [ -d "$TEMPLATES_DIR/memory/$d" ]; then pass "记忆目录存在: memory/$d"; else fail "记忆目录缺失: memory/$d"; fi
done

echo ""
echo "== 2. 技能 frontmatter 校验 =="
for skill in "$TEMPLATES_DIR"/skills/*/SKILL.md; do
  name="$(basename "$(dirname "$skill")")"
  first="$(head -n 1 "$skill")"
  if [ "$first" = "---" ]; then pass "$name: 第 1 行是 ---"; else fail "$name: 第 1 行不是 ---"; fi
  fm="$(awk 'NR==1 && $0=="---"{f=1; next} f && $0=="---"{exit} f{print}' "$skill")"
  if echo "$fm" | grep -q '^name: '; then pass "$name: 有 name"; else fail "$name: 缺少 name"; fi
  if echo "$fm" | grep -q '^description: '; then pass "$name: 有 description"; else fail "$name: 缺少 description"; fi
  fm_name="$(echo "$fm" | sed -n 's/^name: //p' | head -n 1)"
  if [ "$fm_name" = "$name" ]; then pass "$name: name 与目录名一致"; else fail "$name: name($fm_name) 与目录名不一致"; fi
  if [[ "$fm_name" =~ ^[a-z0-9-]+$ ]]; then pass "$name: name 字符合规"; else fail "$name: name 含非法字符"; fi
done

echo ""
echo "== 3. init.sh 安装到临时目录 =="
bash "$ROOT_DIR/scripts/init.sh" "$TMP_TARGET" >/dev/null
for f in memory/MEMORY.md memory/current.md memory/extract-rules.md \
         skills/soul/SKILL.md skills/soul/references/DIARY.md skills/save-memory/SKILL.md \
         skills/spec-solver/SKILL.md skills/yd/SKILL.md \
         skills/add/SKILL.md skills/add/REFERENCE.md; do
  if [ -f "$TMP_TARGET/.claude/$f" ]; then pass "已安装: .claude/$f"; else fail "未安装: .claude/$f"; fi
done

echo ""
echo "== 3.5 版本清单 lock 文件 =="
if [ -f "$TMP_TARGET/.claude/hhai-work.lock.json" ] && grep -q '"template": "hhai-work"' "$TMP_TARGET/.claude/hhai-work.lock.json"; then
  pass "已写入版本清单 .claude/hhai-work.lock.json"
else
  fail "缺少版本清单 .claude/hhai-work.lock.json"
fi
if grep -q '"templateVersion"' "$TMP_TARGET/.claude/hhai-work.lock.json" && grep -q '"localFiles"' "$TMP_TARGET/.claude/hhai-work.lock.json" && grep -q '"skillOverrides"' "$TMP_TARGET/.claude/hhai-work.lock.json"; then
  pass "lock 含 templateVersion / localFiles / skillOverrides"
else
  fail "lock 缺少 templateVersion / localFiles / skillOverrides"
fi

echo ""
echo "== 4. 幂等：重复运行不覆盖已有文件 =="
echo "我的记忆" > "$TMP_TARGET/.claude/memory/current.md"
bash "$ROOT_DIR/scripts/init.sh" "$TMP_TARGET" >/dev/null
if [ "$(cat "$TMP_TARGET/.claude/memory/current.md")" = "我的记忆" ]; then
  pass "重复安装不覆盖已有文件"
else
  fail "重复安装覆盖了已有文件"
fi

echo ""
echo "== 5. --skills 只装指定技能 =="
bash "$ROOT_DIR/scripts/init.sh" --skills=soul,save-memory "$TMP_SKILLS" >/dev/null
if [ -d "$TMP_SKILLS/.claude/skills/soul" ] && [ -d "$TMP_SKILLS/.claude/skills/save-memory" ] && [ ! -d "$TMP_SKILLS/.claude/skills/yd" ]; then
  pass "--skills 只安装指定技能"
else
  fail "--skills 行为不符合预期"
fi

echo ""
echo "== 6. --dry-run 不写入任何文件 =="
bash "$ROOT_DIR/scripts/init.sh" --dry-run "$TMP_DRY" >/dev/null
if [ ! -d "$TMP_DRY/.claude" ]; then
  pass "--dry-run 不写入文件"
else
  fail "--dry-run 写入了文件"
fi

echo ""
echo "通过: $PASS  失败: $FAIL"
[ "$FAIL" -eq 0 ]
