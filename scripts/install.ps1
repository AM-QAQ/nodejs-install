# Node.js 首次安装。NODE_VERSION 优先于 NODE_MAJOR。USE_MIRROR=0 禁用备用下载。
& {
  $ErrorActionPreference = 'Stop'
  $ProgressPreference = 'SilentlyContinue'
  [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
  $node = Get-Command node.exe -ErrorAction SilentlyContinue
  $npm = Get-Command npm.cmd -ErrorAction SilentlyContinue
  if ($node -and $npm) {
    & node.exe -v
    if ($LASTEXITCODE) { throw '已有 Node.js 但无法运行，请检查原安装' }
    & npm.cmd -v
    if ($LASTEXITCODE) { throw '已有 npm 但无法运行，请检查原安装' }
    Write-Host '已安装 Node.js 和 npm，未修改现有环境。'
    return
  }
  if ($node -or $npm -or $env:NVM_HOME -or $env:FNM_DIR -or $env:VOLTA_HOME -or
      (Get-Command nvm.exe,fnm.exe,volta.exe -ErrorAction SilentlyContinue) -or
      (Test-Path "$env:ProgramFiles\nodejs") -or (Test-Path 'HKLM:\SOFTWARE\Node.js')) {
    throw '检测到原有程序或版本管理器，请先检查原来的安装。'
  }
  $principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
  if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { throw '请以管理员身份打开 PowerShell' }
  $arch = if ($env:PROCESSOR_ARCHITEW6432) { $env:PROCESSOR_ARCHITEW6432 } else { $env:PROCESSOR_ARCHITECTURE }
  $platform = switch ($arch) {
    'AMD64' { 'x64' }
    'ARM64' { 'arm64' }
    default { throw '仅支持 x64 和 ARM64' }
  }
  $major = if ($env:NODE_MAJOR) { $env:NODE_MAJOR } else { '26' }
  if ($major -notmatch '^\d+\z') { throw 'NODE_MAJOR 必须是数字' }
  $version = $env:NODE_VERSION -replace '^v', ''
  if (-not $version) {
    $list = Invoke-RestMethod https://nodejs.org/dist/index.json -UseBasicParsing -TimeoutSec 45
    $hit = $list | Where-Object { $_.lts -is [string] -and $_.version -like "v$major.*" } | Select-Object -First 1
    $version = $hit.version -replace '^v', ''
  }
  if ($version -notmatch '^\d+\.\d+\.\d+\z') { throw '找不到对应 LTS 版本或版本号格式无效' }
  $base = "https://nodejs.org/dist/v$version"
  $file = "node-v$version-$platform.msi"
  $sums = (Invoke-WebRequest "$base/SHASUMS256.txt" -UseBasicParsing -TimeoutSec 45).Content
  if ($sums -is [byte[]]) { $sums = [Text.Encoding]::ASCII.GetString($sums) }
  $pattern = '(?m)^([0-9a-f]{64})[ \t]+' + [regex]::Escape($file) + '\r?$'
  if ($sums -notmatch $pattern) { throw '未找到官方校验值，已停止' }
  $expected = $Matches[1]
  $urls = @("$base/$file")
  if ($env:USE_MIRROR -ne '0') { $urls += "https://npmmirror.com/mirrors/node/v$version/$file" }
  $msi = Join-Path $env:TEMP ("node-" + [guid]::NewGuid() + '.msi')
  try {
    $ok = $false
    foreach ($url in $urls) {
      Write-Host "正在下载 $url"
      try { Invoke-WebRequest $url -OutFile $msi -UseBasicParsing -TimeoutSec 300 }
      catch { Write-Warning "下载失败 $url"; continue }
      if ((Get-FileHash $msi -Algorithm SHA256).Hash -ne $expected) { throw '校验失败，已停止安装' }
      if ((Get-AuthenticodeSignature $msi).Status -ne 'Valid') { throw '安装包签名无效' }
      $ok = $true
      break
    }
    if (-not $ok) { throw '下载失败，请检查网络或手动安装' }
    $proc = Start-Process msiexec.exe -ArgumentList '/i', ('"' + $msi + '"'), '/qn', '/norestart' -Wait -PassThru
    if ($proc.ExitCode -notin 0,3010) { throw "安装失败，退出码 $($proc.ExitCode)" }
  } finally { Remove-Item -LiteralPath $msi -Force -ErrorAction SilentlyContinue }
  $env:Path += ';' + [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User')
  $v = & node.exe -v
  if ($LASTEXITCODE -or $v -ne "v$version") { throw 'Node.js 版本验证失败' }
  $npmV = & npm.cmd -v
  if ($LASTEXITCODE -or $npmV -notmatch '^\d+\.\d+\.\d+') { throw 'npm 版本验证失败' }
  if ($env:NPM_REGISTRY) {
    & npm.cmd config set registry $env:NPM_REGISTRY
    if ($LASTEXITCODE) { throw '安装已完成，但指定的 npm 源设置失败' }
  }
  Write-Host "Node.js 安装成功！node $v，npm $npmV"
}
