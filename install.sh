#!/usr/bin/env bash
# hhai-work 远程安装脚本
# 无需 clone：自动下载模板并安装到当前目录的 .claude/ 下。
#
# 用法：
#   curl -fsSL https://raw.githubusercontent.com/ruhua2024/hhai-work/main/install.sh | bash
#   bash <(curl -fsSL https://gitee.com/candlesmeet_0/hhai-work/raw/main/install.sh) [init.sh 的参数...]

set -euo pipefail

GITHUB_TARBALL="https://github.com/ruhua2024/hhai-work/archive/refs/heads/main.tar.gz"
GITEE_ZIP="https://gitee.com/candlesmeet_0/hhai-work/repository/archive/main.zip"

TMP_DIR="$(mktemp -d)"
cleanup() { rm -rf "$TMP_DIR"; }
trap cleanup EXIT

REPO_DIR="$TMP_DIR/repo"
mkdir -p "$REPO_DIR"

# 校验下载解压出来的确实是 hhai-work 模板
valid_repo() {
  [ -f "$REPO_DIR/scripts/init.sh" ] && [ -d "$REPO_DIR/templates" ]
}

download_github() {
  rm -rf "$REPO_DIR" && mkdir -p "$REPO_DIR"
  curl -fsSL --connect-timeout 10 --max-time 60 "$GITHUB_TARBALL" -o "$TMP_DIR/repo.tar.gz" 2>/dev/null || return 1
  tar -xzf "$TMP_DIR/repo.tar.gz" -C "$REPO_DIR" --strip-components=1 2>/dev/null || return 1
  valid_repo
}

download_gitee() {
  rm -rf "$REPO_DIR" && mkdir -p "$REPO_DIR"
  curl -fsSL --connect-timeout 10 --max-time 60 "$GITEE_ZIP" -o "$TMP_DIR/repo.zip" 2>/dev/null || return 1
  local unzip_dir="$TMP_DIR/unzip"
  rm -rf "$unzip_dir" && mkdir -p "$unzip_dir"
  if command -v unzip >/dev/null 2>&1; then
    unzip -q "$TMP_DIR/repo.zip" -d "$unzip_dir" 2>/dev/null || return 1
  elif command -v python3 >/dev/null 2>&1; then
    python3 -m zipfile -e "$TMP_DIR/repo.zip" "$unzip_dir" 2>/dev/null || return 1
  else
    return 1
  fi
  # Gitee 压缩包有顶层目录（如 hhai-work-main），把里面的内容搬出来
  local inner
  inner="$(find "$unzip_dir" -mindepth 1 -maxdepth 1 -type d | head -n 1)"
  [ -n "$inner" ] || return 1
  cp -R "$inner"/. "$REPO_DIR"/ 2>/dev/null || return 1
  valid_repo
}

echo "⬇️  正在下载 hhai-work..."

if download_gitee; then
  echo "✅ 已从 Gitee 下载"
elif download_github; then
  echo "✅ 已从 GitHub 下载"
else
  echo "❌ 下载失败：Gitee 和 GitHub 都访问不了，请检查网络后重试。" >&2
  echo "   也可以手动安装：" >&2
  echo "   git clone https://gitee.com/candlesmeet_0/hhai-work.git" >&2
  echo "   cd 你的项目 && bash hhai-work/scripts/init.sh" >&2
  exit 1
fi

# 交给 init.sh 完成安装（参数原样透传：--skills=... / --force / 目标目录）
bash "$REPO_DIR/scripts/init.sh" "$@"
