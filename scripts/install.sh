#!/usr/bin/env bash
# 首次安装。NODE_VERSION 优先于 NODE_MAJOR。USE_MIRROR=0 禁用备用下载。
main() {
  set -euo pipefail
  die() { echo "[Node.js] $*" >&2; exit 1; }
  existing() { die "已有 Node.js、npm 或版本管理器，未覆盖。请先按教程验证原安装。"; }
  owner_home="$HOME"
  if [ -n "${SUDO_USER:-}" ] && [ "$SUDO_USER" != root ]; then
    owner_home=$(getent passwd "$SUDO_USER" | cut -d: -f6)
    [ -n "$owner_home" ] || die "无法确定当前用户目录"
  fi
  if command -v node >/dev/null && command -v npm >/dev/null; then
    node -v && npm -v || existing
    echo "已安装 Node.js 和 npm，未修改现有环境。"
    return 0
  fi
  for cmd in node npm npx fnm nvm volta; do
    if command -v "$cmd" >/dev/null; then existing; fi
  done
  for path in "$owner_home/.nvm" "$owner_home/.fnm" "$owner_home/.local/share/fnm" \
      "$owner_home/Library/Application Support/fnm" "$owner_home/.volta" "$owner_home/.asdf/installs/nodejs" \
      /opt/homebrew/bin/node /usr/local/lib/node_modules/npm /usr/local/bin/{node,npm,npx}; do
    if [ -e "$path" ] || [ -L "$path" ]; then existing; fi
  done
  case "$(uname -s)" in
    Linux) os=linux; [ "$(id -u)" -eq 0 ] || die "请按教程使用 sudo bash" ;;
    Darwin) os=darwin; [ "$(id -u)" -ne 0 ] || die "Mac 请直接运行，不要加 sudo" ;;
    *) die "不支持当前系统" ;;
  esac
  case "$(uname -m)" in
    x86_64|amd64) arch=x64 ;;
    arm64|aarch64) arch=arm64 ;;
    *) die "仅支持 x64 和 ARM64" ;;
  esac
  for cmd in curl tar awk; do command -v "$cmd" >/dev/null || die "缺少 $cmd"; done
  major="${NODE_MAJOR:-26}"
  [[ $major =~ ^[0-9]+$ ]] || die "NODE_MAJOR 必须是数字"
  tmp=$(mktemp -d)
  trap 'rm -f "$tmp/node" "$tmp/index" "$tmp/sums" "$tmp/node.tar.xz"; rmdir "$tmp" 2>/dev/null || true' EXIT
  version="${NODE_VERSION:-}"
  version="${version#v}"
  if [ -z "$version" ]; then
    curl -fsSL --max-time 45 https://nodejs.org/dist/index.json -o "$tmp/index" || die "读取官方版本失败，请检查网络或手动安装"
    version=$(awk -v m="$major" 'BEGIN{RS="}"}
      /"lts"[[:space:]]*:[[:space:]]*"/ && match($0, /"version"[[:space:]]*:[[:space:]]*"v[0-9]+\.[0-9]+\.[0-9]+"/) {
        v=substr($0,RSTART,RLENGTH); sub(/^.*"v/,"",v); sub(/"$/,"",v)
        if (index(v,m ".")==1) {print v; exit}
      }' "$tmp/index")
  fi
  [[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || die "找不到对应 LTS 版本或版本号格式无效"
  file="node-v$version-$os-$arch.tar.xz"
  base="https://nodejs.org/dist/v$version"
  curl -fsSL --max-time 45 "$base/SHASUMS256.txt" -o "$tmp/sums" || die "无法获取官方校验值"
  expected=$(awk -v f="$file" '$2==f {print $1}' "$tmp/sums")
  [[ $expected =~ ^[a-f0-9]{64}$ ]] || die "缺少官方校验值，已停止"
  echo "正在下载 Node.js $version..."
  if ! curl -fsSL --max-time 300 "$base/$file" -o "$tmp/node.tar.xz"; then
    [ "${USE_MIRROR:-1}" != 0 ] || die "官方下载失败"
    curl -fsSL --max-time 300 "https://npmmirror.com/mirrors/node/v$version/$file" -o "$tmp/node.tar.xz" || die "备用下载失败"
  fi
  if command -v sha256sum >/dev/null; then actual=$(sha256sum "$tmp/node.tar.xz")
  else actual=$(shasum -a 256 "$tmp/node.tar.xz"); fi
  [ "${actual%% *}" = "$expected" ] || die "校验失败，已停止安装"

  if [ "$os" = linux ]; then
    if ! command -v xz >/dev/null || ! ldconfig -p 2>/dev/null | grep 'libatomic.so.1' >/dev/null; then
      echo "正在安装解压工具和 Node.js 运行库..."
      if command -v apt-get >/dev/null; then
        apt-get update
        DEBIAN_FRONTEND=noninteractive apt-get install -y xz-utils libatomic1 libstdc++6
      elif command -v dnf >/dev/null; then
        dnf install -y xz libatomic libstdc++
      else
        die "请先安装 xz、libatomic 和 libstdc++"
      fi
    fi
  fi
  # 先验证二进制能运行，再安装到系统目录。
  tar -xOf "$tmp/node.tar.xz" "${file%.tar.xz}/bin/node" >"$tmp/node"
  chmod 700 "$tmp/node"
  if [ "$("$tmp/node" -v)" != "v$version" ]; then die "当前系统无法运行该版本，未写入安装目录"; fi
  rm -f "$tmp/node"

  # 独立目录加无覆盖链接，保留已有文件。
  dest="/usr/local/lib/node-v$version-$os-$arch"
  [ ! -e "$dest" ] || existing
  as_root() { if [ "$os" = darwin ]; then sudo "$@"; else "$@"; fi; }
  as_root mkdir -p /usr/local/lib /usr/local/bin
  as_root mkdir "$dest"
  as_root tar -xf "$tmp/node.tar.xz" -C "$dest" --strip-components=1 --no-same-owner
  for cmd in node npm npx; do as_root ln -s "$dest/bin/$cmd" "/usr/local/bin/$cmd"; done
  export PATH="/usr/local/bin:$PATH"
  [ "$(node -v)" = "v$version" ] || die "Node.js 版本验证失败"
  npm_version=$(npm -v) || die "npm 验证失败"
  [[ $npm_version =~ ^[0-9]+\.[0-9]+\.[0-9]+ ]] || die "npm 版本异常"
  if [ -n "${NPM_REGISTRY:-}" ]; then
    if [ -n "${SUDO_USER:-}" ] && [ "$SUDO_USER" != root ]; then
      sudo -u "$SUDO_USER" -H /usr/local/bin/npm config set registry "$NPM_REGISTRY"
    else npm config set registry "$NPM_REGISTRY"; fi
  fi
  echo "Node.js 安装成功！node v$version，npm $npm_version"
}
main "$@"
