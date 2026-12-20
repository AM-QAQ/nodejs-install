#!/usr/bin/env bash
# Node.js 原生一键安装（Linux / macOS，安装官方 LTS 版本，并自动把 npm 源切换为 npmmirror 国内镜像）
# Linux : curl -fsSL https://raw.githubusercontent.com/AM-QAQ/nodejs-install/main/scripts/install.sh | sudo bash
# macOS : curl -fsSL https://raw.githubusercontent.com/AM-QAQ/nodejs-install/main/scripts/install.sh | bash
# 可选环境变量:
#   NODE_MAJOR       LTS 主版本号，默认 26（v26 LTS "Lithium"）
#   NODE_VERSION     指定完整版本号，如 26.15.1（默认取该主版本的最新版）
#   NPM_REGISTRY     npm 镜像地址，默认 https://registry.npmmirror.com；设为 https://registry.npmjs.org 恢复官方源
#   USE_MIRROR=0     从 nodejs.org 官方下载（默认从 npmmirror 镜像下载，失败时回退官方）
main() {
  set -euo pipefail

  NODE_MAJOR="${NODE_MAJOR:-26}"
  NPM_REGISTRY="${NPM_REGISTRY:-https://registry.npmmirror.com}"
  USE_MIRROR="${USE_MIRROR:-1}"

  info() { printf '\033[1;32m[Node.js]\033[0m %s\n' "$*"; }
  die()  { printf '\033[1;31m[Node.js] 错误:\033[0m %s\n' "$*" >&2; exit 1; }

  need() { command -v "$1" >/dev/null 2>&1 || die "缺少命令: $1"; }
  need curl
  need tar

  # 解析版本号
  if [ -n "${NODE_VERSION:-}" ]; then
    VERSION="${NODE_VERSION#v}"
  else
    VERSION="$(curl -fsSL --max-time 30 "https://nodejs.org/dist/index.json" 2>/dev/null \
      | grep -oE "\"version\":\"v${NODE_MAJOR}\\.[0-9]+\\.[0-9]+\"" | head -n1 | grep -oE '[0-9]+[.][0-9]+[.][0-9]+' || true)"
    if [ -z "$VERSION" ]; then
      VERSION="$(curl -fsSL --max-time 30 "https://npmmirror.com/mirrors/node/index.json" \
        | grep -oE "\"version\":\"v${NODE_MAJOR}\\.[0-9]+\\.[0-9]+\"" | head -n1 | grep -oE '[0-9]+[.][0-9]+[.][0-9]+' || true)"
    fi
    [ -n "$VERSION" ] || VERSION="26.15.1"
  fi

  case "$(uname -m)" in
    x86_64|amd64) NARCH=x64 ;;
    aarch64|arm64) NARCH=arm64 ;;
    *) die "不支持的 CPU 架构: $(uname -m)" ;;
  esac

  case "$(uname -s)" in
    Linux)  OS=linux ;;
    Darwin) OS=darwin; [ "$(id -u)" -ne 0 ] || die "macOS 请不要用 sudo 运行本脚本" ;;
    *) die "不支持的系统: $(uname -s)（Windows 请使用 scripts/install.ps1）" ;;
  esac

  PKG="node-v${VERSION}-${OS}-${NARCH}.tar.xz"
  if [ "$USE_MIRROR" = "1" ]; then
    URLS=("https://npmmirror.com/mirrors/node/v${VERSION}/${PKG}" "https://nodejs.org/dist/v${VERSION}/${PKG}")
  else
    URLS=("https://nodejs.org/dist/v${VERSION}/${PKG}" "https://npmmirror.com/mirrors/node/v${VERSION}/${PKG}")
  fi

  TMP="$(mktemp -d)"
  trap 'rm -rf "$TMP"' EXIT
  ok=0
  for u in "${URLS[@]}"; do
    info "下载 $u"
    if curl -fL --retry 2 --max-time 900 -o "$TMP/$PKG" "$u"; then ok=1; break; fi
    info "下载失败，尝试下一个地址"
  done
  [ "$ok" = "1" ] || die "Node.js 安装包下载失败"

  if [ "$OS" = "linux" ]; then
    SUDO=""
    if [ "$(id -u)" -ne 0 ]; then command -v sudo >/dev/null 2>&1 || die "请使用 root 运行，或先安装 sudo"; SUDO="sudo"; fi
    PREFIX=/usr/local
    info "解压安装到 $PREFIX"
    $SUDO mkdir -p "$PREFIX"
    $SUDO tar -xf "$TMP/$PKG" -C "$PREFIX" --strip-components=1 --no-same-owner
    hash -r 2>/dev/null || true
  else
    PREFIX=/usr/local
    info "解压安装到 $PREFIX（需要输入密码以获得管理员权限）"
    sudo mkdir -p "$PREFIX"
    sudo tar -xf "$TMP/$PKG" -C "$PREFIX" --strip-components=1 --no-same-owner
    export PATH="$PREFIX/bin:$PATH"
    hash -r 2>/dev/null || true
  fi

  command -v node >/dev/null 2>&1 || die "node 安装后未找到，请检查上面的输出"
  node -v
  npm -v

  info "设置 npm 镜像: $NPM_REGISTRY"
  if [ "$OS" = "linux" ] && [ -n "${SUDO_USER:-}" ] && [ "${SUDO_USER}" != "root" ]; then
    # 以 sudo 运行时，把镜像写入实际用户的 ~/.npmrc
    sudo -u "$SUDO_USER" -H npm config set registry "$NPM_REGISTRY"
  else
    npm config set registry "$NPM_REGISTRY"
  fi

  cat <<EOF

==================== Node.js 安装完成 ====================
  node 版本 : $(node -v)
  npm 版本  : $(npm -v)
  npm 镜像  : $(npm config get registry)
  安装位置  : $PREFIX/bin

  如当前终端找不到 node，请新开一个终端再运行 node -v
==========================================================
EOF
}
main "$@"
