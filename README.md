# Node.js 安装教程

**只选一种方式。** 选你的系统，复制命令一键安装。想自己操作就展开对应的手动步骤。

[Windows](#windows) · [macOS](#macos) · [Linux](#linux) · [安装遇到问题](#安装遇到问题)

适合个人电脑首次安装。已装过请先按手动步骤末尾的方法验证。配图仅供参考。

## Windows

按 `Win + S`，搜索 `PowerShell`，点击 **以管理员身份运行 → 是**。复制下面的命令，粘贴并按回车。

```powershell
irm https://raw.githubusercontent.com/AM-QAQ/nodejs-install/main/scripts/install.ps1 | iex
```

看到 **node 和 npm 两个版本号** 就成功了。

<details>
<summary>展开 Windows 手动安装步骤</summary>

不确定电脑类型？按 `Win + S` 搜索并打开 **系统信息**，查看 **系统类型**。

1. 下载 [Node.js 安装程序（大多数 Intel / AMD 电脑）](../../releases/latest/download/nodejs-windows-x64.msi)。只有 ARM 电脑才选 [ARM64 版](../../releases/latest/download/nodejs-windows-arm64.msi)。
2. 双击 `.msi`，点击 **Next**，阅读并接受许可。在 **Custom Setup** 页面保持默认，确认 **npm package manager** 和 **Add to PATH** 都启用。
3. 额外开发工具可以不勾选。点击 **Next → Install → Finish**。

![Node.js 安装向导中的 Add to PATH](assets/win-step1-msi.png)

关掉原来的终端，按 `Win + R`，输入 `cmd` 并回车，逐行运行。

```bat
node -v
npm.cmd -v
```

看到**两个版本号**就成功了。

![Node.js 与 npm 的版本号示例](assets/win-step2-verify.png)

</details>

## macOS

按 `Command + 空格`，输入「终端」并回车。粘贴命令并回车。如需密码，输入电脑登录密码并回车，输入时不显示字符。

```bash
curl -fsSL https://raw.githubusercontent.com/AM-QAQ/nodejs-install/main/scripts/install.sh | bash
```

看到 **node 和 npm 两个版本号** 就成功了。

<details>
<summary>展开 macOS 手动安装步骤</summary>

下载 [Node.js 安装程序（苹果芯片和 Intel 通用）](../../releases/latest/download/nodejs-macos.pkg)。双击 `.pkg`，按提示点击 **继续 → 安装**，输入 Mac 登录密码，完成后关闭窗口。

![Mac 安装 Node.js](assets/mac-step1-pkg.png)

新开终端，逐行运行。

```bash
node -v
npm -v
```

看到**两个版本号**就成功了。

</details>

## Linux

适用于 Ubuntu / Debian。打开终端（Ubuntu 可按 `Ctrl + Alt + T`）。粘贴命令并回车。如需密码，输入电脑登录密码并回车，输入时不显示字符。

```bash
curl -fsSL https://raw.githubusercontent.com/AM-QAQ/nodejs-install/main/scripts/install.sh | sudo bash
```

看到 **node 和 npm 两个版本号** 就成功了。

<details>
<summary>展开 Linux 手动安装步骤</summary>

在终端运行 `uname -m`。按结果下载一个文件，保存到浏览器默认下载目录。

- `x86_64` 选 [Linux x64 版](../../releases/latest/download/nodejs-linux-x64.tar.xz)。
- `aarch64` 或 `arm64` 选 [Linux ARM64 版](../../releases/latest/download/nodejs-linux-arm64.tar.xz)。

在文件管理器中打开下载文件夹，在空白处右键选择 **在终端中打开**。以下命令仅用于首次安装。请在同一个终端逐行执行，遇到报错就停下。

```bash
sudo apt update
sudo apt install -y xz-utils libatomic1 libstdc++6
arch=$(uname -m)
case "$arch" in x86_64) file=nodejs-linux-x64.tar.xz ;; aarch64|arm64) file=nodejs-linux-arm64.tar.xz ;; esac
sudo mkdir -p /opt /usr/local/bin
sudo mkdir /opt/nodejs
sudo tar -xf "$file" -C /opt/nodejs --strip-components=1 --no-same-owner
sudo ln -s /opt/nodejs/bin/node /opt/nodejs/bin/npm /opt/nodejs/bin/npx /usr/local/bin/
node -v
npm -v
```

看到**两个版本号**就成功了。

</details>

## 安装遇到问题

<details>
<summary>点击查看解决方法</summary>

**找不到 node 或 npm**　关闭所有终端并重新打开。Windows 请确认安装时启用了 **Add to PATH** 和 **npm package manager**。

**PowerShell 提示禁止运行 npm.ps1**　用 `npm.cmd -v` 验证即可，无需更改执行策略。

**提示已有版本管理器**　请使用原来的版本管理器安装或选择 Node.js，再检查两个版本号。

**脚本下载失败**　可展开对应系统的手动步骤。Ubuntu / Debian 提示没有 `curl` 时，先运行 `sudo apt update && sudo apt install -y curl`。

</details>

[安装包下载](../../releases/latest) · 每月两次自动检查官方更新，有新版本时同步安装包。
