# Node.js 原生一键安装（Windows，静默安装官方 LTS 版本的 MSI，并自动把 npm 源切换为 npmmirror 国内镜像）
# 远程执行（以管理员身份打开 PowerShell）: irm https://raw.githubusercontent.com/AM-QAQ/nodejs-install/main/scripts/install.ps1 | iex
# 可选环境变量:
#   $env:NODE_MAJOR      LTS 主版本号，默认 26（v26 LTS "Lithium"）
#   $env:NODE_VERSION    指定完整版本号，如 26.15.1（默认取该主版本的最新版）
#   $env:NPM_REGISTRY    npm 镜像地址，默认 https://registry.npmmirror.com；设为 https://registry.npmjs.org 恢复官方源
#   $env:USE_MIRROR='0'  从 nodejs.org 官方下载（默认从 npmmirror 镜像下载，失败时回退官方）
& {
  $ErrorActionPreference = 'Stop'
  [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
  $ProgressPreference = 'SilentlyContinue'

  function Info($m) { Write-Host "[Node.js] $m" -ForegroundColor Green }
  function Die($m)  { Write-Host "[Node.js] 错误: $m" -ForegroundColor Red; throw $m }

  $principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
  if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Die '请以管理员身份打开 PowerShell 后再运行本脚本'
  }

  $major = if ($env:NODE_MAJOR) { $env:NODE_MAJOR } else { '26' }
  $registry = if ($env:NPM_REGISTRY) { $env:NPM_REGISTRY } else { 'https://registry.npmmirror.com' }

  $version = $env:NODE_VERSION
  if ($version) { $version = $version -replace '^v', '' }
  if (-not $version) {
    foreach ($idx in @('https://nodejs.org/dist/index.json', 'https://npmmirror.com/mirrors/node/index.json')) {
      try {
        $list = Invoke-RestMethod -Uri $idx -UseBasicParsing
        $hit = $list | Where-Object { $_.version -match "^v$major\.\d+\.\d+$" } | Select-Object -First 1
        if ($hit) { $version = $hit.version -replace '^v', ''; break }
      } catch { }
    }
    if (-not $version) { $version = '26.15.1' }
  }

  $arch = $env:PROCESSOR_ARCHITECTURE
  if ($env:PROCESSOR_ARCHITEW6432) { $arch = $env:PROCESSOR_ARCHITEW6432 }
  $msiArch = if ($arch -eq 'ARM64') { 'arm64' } else { 'x64' }
  $file = "node-v$version-$msiArch.msi"
  if ($env:USE_MIRROR -eq '0') {
    $urls = @("https://nodejs.org/dist/v$version/$file", "https://npmmirror.com/mirrors/node/v$version/$file")
  } else {
    $urls = @("https://npmmirror.com/mirrors/node/v$version/$file", "https://nodejs.org/dist/v$version/$file")
  }

  $msi = Join-Path $env:TEMP $file
  $downloaded = (Test-Path $msi) -and ((Get-Item $msi).Length -gt 10MB)
  if (-not $downloaded) {
    foreach ($u in $urls) {
      try {
        Info "下载 $u"
        Invoke-WebRequest -Uri $u -OutFile $msi -UseBasicParsing
        if ((Get-Item $msi).Length -gt 10MB) { $downloaded = $true; break }
      } catch { Write-Host '[Node.js] 下载失败，尝试下一个地址' -ForegroundColor Yellow }
    }
  }
  if (-not $downloaded) { Die 'Node.js 安装包下载失败' }

  Info "静默安装 Node.js v$version（默认包含 npm 并添加到 PATH）"
  $log = Join-Path $env:TEMP 'nodejs-install.log'
  $p = Start-Process -FilePath 'msiexec.exe' -ArgumentList '/i', "`"$msi`"", '/qn', '/norestart', '/l*v', "`"$log`"" -Wait -PassThru
  if ($p.ExitCode -ne 0 -and $p.ExitCode -ne 3010) { Die "msiexec 退出码: $($p.ExitCode)，日志: $log" }
  Remove-Item $msi -Force -ErrorAction SilentlyContinue

  $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')
  $nodeDir = Join-Path $env:ProgramFiles 'nodejs'
  if (-not (Test-Path (Join-Path $nodeDir 'node.exe'))) { Die '安装后未找到 node.exe' }
  $env:Path = "$nodeDir;$env:Path"

  Info "设置 npm 镜像: $registry"
  & (Join-Path $nodeDir 'npm.cmd') config set registry $registry | Out-Null

  $nodeV = & (Join-Path $nodeDir 'node.exe') -v
  $npmV = & (Join-Path $nodeDir 'npm.cmd') -v

  Write-Host ''
  Write-Host '==================== Node.js 安装完成 ===================='
  Write-Host "  node 版本 : $nodeV"
  Write-Host "  npm 版本  : $npmV"
  Write-Host "  npm 镜像  : $registry"
  Write-Host "  安装位置  : $nodeDir"
  Write-Host ''
  Write-Host '  请新开一个终端，运行 node -v 和 npm -v 验证'
  Write-Host '=========================================================='
}
