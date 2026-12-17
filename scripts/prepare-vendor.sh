#!/bin/sh
# 检查 Resilio Sync 厂商资产是否已就位。
# 说明：rslsync 为专有闭源二进制，glibc 运行库来自 Ubuntu 24.04 ports；
# 本仓库不自动从上游拉取（官方 APT 源结构随版本变化，且专有资产再分发受许可约束）。
# 资产需在可信环境按 README「厂商资产溯源」装配到 resilio-sync/files/assets/<arch>/。
#
# 用法: bash scripts/prepare-vendor.sh <x86_64|aarch64_generic>
set -eu

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
ARCH="${1:?usage: prepare-vendor.sh <x86_64|aarch64_generic>}"

case "$ARCH" in
  x86_64|aarch64_generic) ;;
  *) echo "unsupported arch: $ARCH" >&2; exit 1 ;;
esac

DEST="$REPO_ROOT/resilio-sync/files/assets/$ARCH"
MISSING=""

[ -f "$DEST/rslsync" ] || MISSING="$MISSING  rslsync\n"
[ -f "$DEST/rslsync.sh" ] || MISSING="$MISSING  rslsync.sh\n"
[ -d "$DEST/glibc" ] || MISSING="$MISSING  glibc/\n"

if [ -n "$MISSING" ]; then
  echo ">> vendor assets missing for $ARCH:" >&2
  printf '%s' "$MISSING" >&2
  cat >&2 <<'EOF'
   来源（参见 README「厂商资产溯源」）:
   - rslsync : Resilio 官方 Debian 包 resilio-sync_3.1.2.1076-1_<amd64|arm64>.deb，解包 /usr/bin/rslsync
   - glibc/  : Ubuntu 24.04 (noble) ports 的 libc6 / libgcc-s1 / libcrypt1(libxcrypt) 运行库
   就位后重跑本脚本即可。
EOF
  exit 1
fi

echo ">> vendor assets staged: $DEST"
ls -lh "$DEST"
