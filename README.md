# nodejs-install

<p align="center"><a href="#一一键安装脚本"><b>一键安装脚本</b></a> &nbsp;|&nbsp; <a href="#二手动安装"><b>手动安装</b></a> &nbsp;|&nbsp; <a href="#windows-安装"><b>Windows</b></a> &nbsp;|&nbsp; <a href="#macos-安装"><b>macOS</b></a> &nbsp;|&nbsp; <a href="#linux-安装"><b>Linux</b></a></p>

## 一、一键安装脚本

### Windows

以**管理员身份**打开 PowerShell：

```powershell
irm https://raw.githubusercontent.com/AM-QAQ/nodejs-install/main/scripts/install.ps1 | iex
```

### macOS

```bash
curl -fsSL https://raw.githubusercontent.com/AM-QAQ/nodejs-install/main/scripts/install.sh | bash
```

### Linux

```bash
curl -fsSL https://raw.githubusercontent.com/AM-QAQ/nodejs-install/main/scripts/install.sh | sudo bash
```

> 无需下载仓库，自动安装 Node.js LTS（含 npm），并把 npm 源设置为 `https://registry.npmmirror.com`，可用环境变量 `NPM_REGISTRY` 修改。

---

## 二、手动安装

### 下载安装包

| 系统 | 安装包 | 下载 |
| --- | --- | --- |
| Windows | x64 MSI 安装程序 | [nodejs-windows-x64.msi](../../releases/latest/download/nodejs-windows-x64.msi) |
| Windows | ARM64 MSI 安装程序 | [nodejs-windows-arm64.msi](../../releases/latest/download/nodejs-windows-arm64.msi) |
| macOS | PKG 安装程序（通用） | [nodejs-macos.pkg](../../releases/latest/download/nodejs-macos.pkg) |
| Linux | x64 二进制包 | [nodejs-linux-x64.tar.xz](../../releases/latest/download/nodejs-linux-x64.tar.xz) |
| Linux | ARM64 二进制包 | [nodejs-linux-arm64.tar.xz](../../releases/latest/download/nodejs-linux-arm64.tar.xz) |

> 安装包由 GitHub Actions 每两周（每月 1 日、15 日 10:00）自动检查 Node.js 官方更新并同步到 [Releases](../../releases/latest)，无更新自动跳过。

---

## Windows 安装

### 第 1 步：运行 MSI 安装程序

双击 `nodejs-windows-x64.msi`（ARM 电脑用 `nodejs-windows-arm64.msi`），一路点击 **Next**。在 **Custom Setup** 页面保持默认，其中 **Add to PATH** 必须保持启用，否则终端找不到 `node` 命令；如提示安装 **Tools for Native Modules**，可不勾选。最后点击 **Install**，完成后点击 **Finish**。

![Windows：Node.js 安装向导 Custom Setup 页面](assets/win-step1-msi.png)

### 第 2 步：验证安装

新开一个 PowerShell 或命令提示符，运行：

```powershell
node -v
npm -v
```

分别显示版本号即安装成功。

![Windows：验证 Node.js 与 npm](assets/win-step2-verify.png)

### 第 3 步：设置 npm 国内镜像

```powershell
npm config set registry https://registry.npmmirror.com
npm config get registry
```

![Windows：设置 npm 国内镜像](assets/win-step3-mirror.png)

---

## macOS 安装

### 第 1 步：安装 Node.js

双击 `nodejs-macos.pkg`，一路点击 **继续 → 安装**，输入密码后点击 **完成**。也可以使用 Homebrew 安装：`brew install node`。

![macOS：安装 Node.js](assets/mac-step1-pkg.png)

### 第 2 步：验证并设置 npm 国内镜像

新开一个「终端」运行：

```bash
node -v
npm -v
npm config set registry https://registry.npmmirror.com
npm config get registry
```

![macOS：验证 Node.js 并设置 npm 镜像](assets/mac-step2-verify.png)

---

## Linux 安装

### 第 1 步：安装 Node.js

下载官方二进制包并解压到 `/usr/local`（以 x64 为例，ARM 电脑使用 `nodejs-linux-arm64.tar.xz`）：

```bash
tar -xf nodejs-linux-x64.tar.xz
sudo cp -r node-v26.*-linux-x64/* /usr/local/
```

### 第 2 步：验证并设置 npm 国内镜像

```bash
node -v
npm -v
npm config set registry https://registry.npmmirror.com
npm config get registry
```

![Linux：安装、验证 Node.js 并设置 npm 镜像](assets/linux-step1-install.png)
