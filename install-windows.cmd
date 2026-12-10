@echo off
setlocal DisableDelayedExpansion
rem Antigravity Desktop zh-CN one-click installer (Windows) - wutuobangai.top - MIT
rem Top part: plain batch (ASCII only). Below the marker: PowerShell (UTF-8). Keep this file UTF-8.
set "AGY_ZHCN_SELF=%~f0"
set "AGY_ZHCN_DIR=%~dp0"
set "AGY_ZHCN_PS=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
if not exist "%AGY_ZHCN_PS%" set "AGY_ZHCN_PS=powershell.exe"
"%AGY_ZHCN_PS%" -NoLogo -NoProfile -ExecutionPolicy Bypass -Command "$t=[IO.File]::ReadAllText($env:AGY_ZHCN_SELF,[Text.Encoding]::UTF8); $i=$t.IndexOf('#PS_'+'BEGIN#'); if($i -lt 0){Write-Host 'This installer file is damaged. Please download it again.'; exit 3}; & ([ScriptBlock]::Create($t.Substring($i)))"
set "AGY_ZHCN_RC=%ERRORLEVEL%"
if "%AGY_ZHCN_RC%"=="0" exit /b 0
if "%AGY_ZHCN_RC%"=="10" exit /b 1
echo.
echo Something went wrong (code %AGY_ZHCN_RC%). Get help: https://wutuobangai.top/index.html#wechat
pause
exit /b %AGY_ZHCN_RC%
#PS_BEGIN#
# 反重力（Antigravity Desktop）一键汉化 · Windows 版 · 乌托邦 AI wutuobangai.top · MIT
# 做的事：核对并取得汉化包 → 等你退出 Antigravity → 解开 → 交给汉化包自带的程序完成汉化。
# 汉化包是第三方开源组件（MIT，见 NOTICE），原样使用，每次都核对 SHA-256。
# 不需要先解压别的东西：这个文件单独放哪儿双击都行，缺的会自己下载。
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

# 这个文件自带的汉化包版本。运行时还会向我们网站问一次有没有更新的，问不到就用这里写的。
$Pinned = @{
  version    = '3.1.14'
  sha256     = 'af346c41c51c8cbf68ad9e1aa7131e9f65d76b2ee5d7652b817c36443d5f0e4e'
  url        = 'https://cdn.wutuobangai.com/assets/top/site/assets/antigravity-zhcn-20261211/agy-pack-v3.1.14.af346c41c5.zip'
  max_client = '2.39.0'
}
$LatestUrl      = 'https://wutuobangai.top/antigravity-zhcn/latest.txt'
$ContactLine    = '遇到问题找我们：https://wutuobangai.top/index.html#wechat'
$GoogleDownload = 'https://antigravity.google/download'
$UrlPattern     = '^https://cdn\.wutuobangai\.com/assets/top/site/assets/antigravity-zhcn-[0-9]{8}/agy-pack-v[0-9]{1,5}\.[0-9]{1,5}\.[0-9]{1,5}\.[0-9a-f]{10}\.zip$'
$VerPattern     = '^[0-9]{1,5}\.[0-9]{1,5}\.[0-9]{1,5}$'

# 自测开关（客户用不到）：AGY_ZHCN_HOME 换存放目录；AGY_ZHCN_DRYRUN=1 只走到汉化前一步；AGY_ZHCN_NOPAUSE=1 结束不等按键。
$DryRun  = ($env:AGY_ZHCN_DRYRUN -eq '1')
$NoPause = ($env:AGY_ZHCN_NOPAUSE -eq '1')

function Say([string]$Text, [string]$Color) {
  if ($Color) { Write-Host $Text -ForegroundColor $Color } else { Write-Host $Text }
}

function Wait-Close {
  if ($NoPause) { return }
  Write-Host ''
  Write-Host '按任意键关闭这个窗口 …'
  try {
    Start-Sleep -Milliseconds 300
    while ([Console]::KeyAvailable) { [void][Console]::ReadKey($true) }
    [void][Console]::ReadKey($true)
  } catch { Start-Sleep -Seconds 20 }
}

function Stop-Install([string]$Why) {
  Write-Host ''
  Say ('没装成：' + $Why) 'Yellow'
  Say '把这个窗口拍张照或截个图发给我们，我们帮你看。'
  Say $ContactLine
  Wait-Close
  exit 10
}

function Test-Sha([string]$Path, [string]$Sha) {
  if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { return $false }
  return ((Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToLowerInvariant() -eq $Sha.ToLowerInvariant())
}

function Test-PackDir([string]$Dir) {
  foreach ($rel in @('win启动\启动中文.bat', 'win启动\配套程序\node.exe', '语言包\核心程序\scripts\start-local.mjs', '语言包\核心程序\package.json', '语言包\dom-translations.json')) {
    if (-not (Test-Path -LiteralPath (Join-Path $Dir $rel) -PathType Leaf)) { return $false }
  }
  return $true
}

# 上次中断留下的半截文件，开工前清掉（只清我们自己目录里、自己起的名字）
function Clear-Leftovers([string]$Root) {
  foreach ($d in @(Get-ChildItem -LiteralPath $Root -Directory -ErrorAction SilentlyContinue)) {
    # 第二种名字是 12 月 1 日那版旧入口解压到一半留下的
    if ($d.Name -cmatch '^_t[0-9a-f]{6}$' -or $d.Name -cmatch '^v[0-9]+\.[0-9]+\.[0-9]+\.[0-9a-f]{32}$') {
      Remove-Item -LiteralPath $d.FullName -Recurse -Force -ErrorAction SilentlyContinue
    }
  }
  foreach ($f in @(Get-ChildItem -LiteralPath $Root -File -ErrorAction SilentlyContinue)) {
    if ($f.Name -cmatch '^pack-v[0-9]+\.[0-9]+\.[0-9]+\.zip\.part$') { Remove-Item -LiteralPath $f.FullName -Force -ErrorAction SilentlyContinue }
  }
}

# 装成功以后，把以前版本的汉化包清掉（每版约 300MB），只留当前这一版
function Remove-OldPacks([string]$Root, [string]$Version) {
  foreach ($d in @(Get-ChildItem -LiteralPath $Root -Directory -ErrorAction SilentlyContinue)) {
    if ($d.Name -cmatch '^v[0-9]+\.[0-9]+\.[0-9]+$' -and $d.Name -ne ('v' + $Version)) {
      Remove-Item -LiteralPath $d.FullName -Recurse -Force -ErrorAction SilentlyContinue
    }
  }
  foreach ($f in @(Get-ChildItem -LiteralPath $Root -File -ErrorAction SilentlyContinue)) {
    if ($f.Name -cmatch '^pack-v[0-9]+\.[0-9]+\.[0-9]+\.zip$' -and $f.Name -ne ('pack-v' + $Version + '.zip')) {
      Remove-Item -LiteralPath $f.FullName -Force -ErrorAction SilentlyContinue
    }
  }
}

# $A 比 $B 新才返回真；任何一边不是正常版本号都当作「不新」
function Test-Newer([string]$A, [string]$B) {
  try { return ([version]$A -gt [version]$B) } catch { return $false }
}

# 版本信息是四行 key=value；每一项都按固定格式核过才用，地址只认我们自己 CDN 上放汉化包的位置
function Read-PackInfo([string]$Text) {
  if (-not $Text -or $Text.Length -gt 4096) { return $null }
  $info = @{}
  foreach ($line in ($Text -split "`n")) {
    $line = $line.Trim()
    if ($line -cmatch '^([a-z0-9_]+)=(.+)$') { $info[$Matches[1]] = $Matches[2].Trim() }
  }
  if ([string]$info.version -cnotmatch $VerPattern) { return $null }
  if ([string]$info.sha256 -cnotmatch '^[0-9a-f]{64}$') { return $null }
  if ([string]$info.url -cnotmatch $UrlPattern) { return $null }
  if ([string]$info.max_client -cnotmatch $VerPattern) { $info.max_client = '' }
  return $info
}

function Get-LatestInfo {
  try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    $req = [Net.HttpWebRequest]::Create($LatestUrl + '?t=' + [DateTime]::UtcNow.Ticks)
    $req.Timeout = 8000
    $req.ReadWriteTimeout = 8000
    $req.UserAgent = 'wutuobangai-antigravity-zhcn-installer'
    $resp = $req.GetResponse()
    try {
      $reader = New-Object IO.StreamReader($resp.GetResponseStream(), [Text.Encoding]::UTF8)
      $text = $reader.ReadToEnd()
    } finally { $resp.Close() }
    return (Read-PackInfo $text)
  } catch { return $null }
}

# 上次在这台电脑上装成功的是哪一版（网站一时问不到时用，免得把更新的换回旧的）
function Get-LastOkInfo([string]$Root) {
  try {
    $file = Join-Path $Root 'last-ok.txt'
    if (-not (Test-Path -LiteralPath $file -PathType Leaf)) { return $null }
    return (Read-PackInfo ([IO.File]::ReadAllText($file, [Text.Encoding]::UTF8)))
  } catch { return $null }
}

function Save-LastOkInfo([string]$Root, $Pack) {
  try {
    $text = 'version=' + $Pack.version + "`n" + 'sha256=' + $Pack.sha256 + "`n" + 'url=' + $Pack.url + "`n" + 'max_client=' + $Pack.max_client + "`n"
    [IO.File]::WriteAllText((Join-Path $Root 'last-ok.txt'), $text, (New-Object Text.UTF8Encoding($false)))
  } catch { }
}

function Get-ClientVersion {
  try {
    $keys = @(
      'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*',
      'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*',
      'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*'
    )
    foreach ($item in @(Get-ItemProperty -Path $keys -ErrorAction SilentlyContinue)) {
      $name = [string]$item.DisplayName
      if ($name -eq 'Antigravity' -or $name -match '^Antigravity\s+[0-9]') {
        if ([string]$item.DisplayVersion -cmatch '^[0-9]{1,5}\.[0-9]{1,5}\.[0-9]{1,5}') { return $Matches[0] }
      }
    }
  } catch { }
  return ''
}

function Get-PackFile($Pack, [string]$Root, [string]$SelfDir) {
  $cache = Join-Path $Root ('pack-v' + $Pack.version + '.zip')
  if (Test-Sha $cache $Pack.sha256) {
    Say '汉化包已经在这台电脑上，核对通过，不用再下载。'
    return $cache
  }
  # 安装文件旁边放着同一版汉化包的话直接用（没网也能装）
  if ($SelfDir -and (Test-Path -LiteralPath $SelfDir -PathType Container)) {
    foreach ($pattern in @('Antigravity-Windows+Mac*.zip', 'agy-pack*.zip')) {
      foreach ($f in @(Get-ChildItem -LiteralPath $SelfDir -Filter $pattern -File -ErrorAction SilentlyContinue)) {
        if (Test-Sha $f.FullName $Pack.sha256) {
          Copy-Item -LiteralPath $f.FullName -Destination $cache -Force
          Say '用的是安装文件旁边的汉化包，核对通过。'
          return $cache
        }
      }
    }
  }
  $part = $cache + '.part'
  Remove-Item -LiteralPath $part -Force -ErrorAction SilentlyContinue
  Say '正在下载汉化包（约 70MB，一般一两分钟，网慢会久一点）…'
  $ok = $false
  $curl = Join-Path $env:SystemRoot 'System32\curl.exe'
  if (Test-Path -LiteralPath $curl -PathType Leaf) {
    try {
      & $curl '--fail' '--location' '--retry' '2' '--connect-timeout' '15' '--speed-limit' '10240' '--speed-time' '60' '--max-time' '1800' '--ssl-no-revoke' '--proto' '=https' '--proto-redir' '=https' '--progress-bar' '-o' $part $Pack.url | Out-Host
      $ok = ($LASTEXITCODE -eq 0)
    } catch { $ok = $false }
  }
  if (-not $ok) {
    try {
      Remove-Item -LiteralPath $part -Force -ErrorAction SilentlyContinue
      [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
      (New-Object Net.WebClient).DownloadFile($Pack.url, $part)
      $ok = $true
    } catch { $ok = $false }
  }
  if (-not $ok) {
    Remove-Item -LiteralPath $part -Force -ErrorAction SilentlyContinue
    throw '汉化包没下载下来。请检查网络（开着代理就关掉试试，或换个网络），然后重新双击。'
  }
  if (-not (Test-Sha $part $Pack.sha256)) {
    Remove-Item -LiteralPath $part -Force -ErrorAction SilentlyContinue
    throw '下载下来的文件不完整。请重新双击再试一次。'
  }
  Move-Item -LiteralPath $part -Destination $cache -Force
  Say '下载完成，核对通过。'
  return $cache
}

# 只数「窗口还开着」的 Antigravity。关了窗口只剩托盘图标或后台进程的，汉化程序自己会处理，不在这里死等。
function Get-OpenClient {
  return @(Get-Process -Name 'Antigravity' -ErrorAction SilentlyContinue | Where-Object {
    $p = ''
    try { $p = [string]$_.Path } catch { $p = '' }
    ($p -notmatch '\\Antigravity IDE\\') -and ($_.MainWindowHandle -ne [IntPtr]::Zero)
  })
}

function Wait-ClientClosed {
  $shown = $false
  $waited = 0
  $clear = 0
  while ($clear -lt 2) {
    if ((Get-OpenClient).Count -gt 0) {
      $clear = 0
      if (-not $shown) {
        Write-Host ''
        Say 'Antigravity 的窗口还开着。请先保存手头的工作，再把它关掉。' 'Yellow'
        Say '关掉以后这里会自己接着往下走，不用重新双击。'
        $shown = $true
      } elseif (($waited % 60) -eq 0) {
        Say '还在等 Antigravity 的窗口关掉 …（工作保存好再关，不着急）'
      }
      Start-Sleep -Seconds 2
      $waited += 2
    } else {
      $clear++
      if ($shown -and $clear -lt 2) { Start-Sleep -Seconds 1 }
    }
  }
  if ($shown) { Say '窗口已关，继续。'; Start-Sleep -Seconds 1 }
}

function Expand-Pack([string]$Zip, [string]$Root, [string]$Version) {
  $dest = Join-Path $Root ('v' + $Version)
  $destPack = Join-Path $dest 'antigravity汉化包'
  $tmp = Join-Path $Root ('_t' + [guid]::NewGuid().ToString('N').Substring(0, 6))
  Say '正在解开汉化包（大约半分钟）…'
  try {
    try {
      Add-Type -AssemblyName System.IO.Compression.FileSystem
      [IO.Compression.ZipFile]::ExtractToDirectory($Zip, $tmp, [Text.Encoding]::UTF8)
    } catch {
      if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue }
      Expand-Archive -LiteralPath $Zip -DestinationPath $tmp -Force
    }
    if (-not (Test-PackDir (Join-Path $tmp 'antigravity汉化包'))) {
      throw '汉化包解开后不完整，多半是被安全软件拦了。请在安全软件里把它设为信任，再重新双击。'
    }
    # 每次都换成刚核对过的新文件，不沿用旧目录（旧目录可能缺了东西）
    for ($i = 0; $i -lt 3 -and (Test-Path -LiteralPath $dest); $i++) {
      Remove-Item -LiteralPath $dest -Recurse -Force -ErrorAction SilentlyContinue
      if (Test-Path -LiteralPath $dest) { Start-Sleep -Seconds 1 }
    }
    if (Test-Path -LiteralPath $dest) {
      # 旧文件有被占用的删不掉：把新文件盖上去，盖完是完整的就接着用
      & (Join-Path $env:SystemRoot 'System32\robocopy.exe') $tmp $dest '/E' '/R:1' '/W:1' '/NFL' '/NDL' '/NJH' '/NJS' '/NP' | Out-Null
      if (-not (Test-PackDir $destPack)) { throw '旧的汉化文件被占用，换不掉。请重启电脑后再双击一次。' }
      return $destPack
    }
    # 刚解出来的文件安全软件可能还在扫，搬不动就等一下再试；一直搬不动就整份复制过去
    $moved = $false
    for ($i = 0; $i -lt 5 -and -not $moved; $i++) {
      try { [IO.Directory]::Move($tmp, $dest); $moved = $true } catch { Start-Sleep -Seconds 1 }
    }
    if (-not $moved) {
      & (Join-Path $env:SystemRoot 'System32\robocopy.exe') $tmp $dest '/E' '/R:2' '/W:1' '/NFL' '/NDL' '/NJH' '/NJS' '/NP' | Out-Null
      if ($LASTEXITCODE -ge 8 -or -not (Test-PackDir $destPack)) { throw '汉化文件放不进去，多半是被安全软件拦了。请在安全软件里设为信任，或重启电脑后再双击一次。' }
    }
    return $destPack
  } finally {
    if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue }
  }
}

# 第一次装：替客户把四项设置先定好（和 Mac 版一致），免得一上来连答四道题；以后可在「汉化中心」里改。
# 这一步失败不影响安装，汉化程序会自己再问。
function Set-FirstRunDefaults([string]$Node, [string]$Core) {
  $ErrorActionPreference = 'SilentlyContinue'
  $file = Join-Path $Core '_wutuobangai-defaults.mjs'
  try {
    $js = "import { readUserSettings, writeUserSettings } from './src/lib/user-settings.mjs';`n" +
          "const { settings, exists } = await readUserSettings();`n" +
          "if (!exists) await writeUserSettings({ ...settings, onlineTranslate: false, titleAutoTranslate: false, titleWriteBack: false, packAutoUpdate: 'ask', autoFollow: 'ask' });`n"
    [IO.File]::WriteAllText($file, $js, (New-Object Text.UTF8Encoding($false)))
    & $Node $file 2>$null | Out-Null
  } catch { } finally {
    Remove-Item -LiteralPath $file -Force -ErrorAction SilentlyContinue
  }
}

$mutex = $null
try {
  Write-Host ''
  Say '反重力 Antigravity 一键汉化 · Windows 版' 'Cyan'
  Say '全程自动。中间请不要关这个窗口。'
  Say '小提示：别用鼠标点这个黑窗口里面，点了它会暂停；万一停住不动，按一下回车。'
  Write-Host ''

  if ($env:PROCESSOR_ARCHITECTURE -ne 'AMD64' -and $env:PROCESSOR_ARCHITEW6432 -ne 'AMD64') {
    throw '这个安装包只支持普通的 64 位 Windows 10 / 11 电脑（Intel 或 AMD 处理器）。32 位系统和 ARM 处理器的电脑用不了。'
  }
  if (-not $env:LOCALAPPDATA) { throw '系统环境不完整（找不到 LOCALAPPDATA）。' }
  $Root = $env:AGY_ZHCN_HOME
  if (-not $Root) { $Root = Join-Path $env:LOCALAPPDATA 'Antigravity-zhCN' }
  $null = [IO.Directory]::CreateDirectory($Root)

  $mutex = New-Object Threading.Mutex($false, 'Local\wutuobangai-antigravity-zhcn')
  $got = $false
  try { $got = $mutex.WaitOne(0) } catch [Threading.AbandonedMutexException] { $got = $true }
  if (-not $got) { throw '已经有一个汉化窗口在跑了，请回到那个窗口。' }

  Clear-Leftovers $Root

  # 一、用哪一版汉化包：网站通告问得到就听它的（不会比这个文件自带的旧）；问不到就用「自带的」和「上次装成功的」里较新的
  Say '正在看有没有更新的汉化包 …'
  $Pack = $Pinned
  $latest = Get-LatestInfo
  if ($latest) {
    if (Test-Newer $latest.version $Pinned.version) { $Pack = $latest }
  } else {
    $lastOk = Get-LastOkInfo $Root
    if ($lastOk -and (Test-Newer $lastOk.version $Pinned.version)) { $Pack = $lastOk }
  }

  # 二、取得汉化包；新版这次取不到，就退回这个文件自带的那一版
  $zip = $null
  try {
    $zip = Get-PackFile $Pack $Root $env:AGY_ZHCN_DIR
  } catch {
    if ($Pack.version -eq $Pinned.version) { throw }
    Say ('新版汉化包 v' + $Pack.version + ' 这次没取到，先用自带的 v' + $Pinned.version + ' 继续。') 'Yellow'
    $Pack = $Pinned
    $zip = Get-PackFile $Pack $Root $env:AGY_ZHCN_DIR
  }
  $adapt = ''
  if ($Pack.max_client) { $adapt = '（适配到 Antigravity ' + $Pack.max_client + '）' }
  Say ('汉化包版本：v' + $Pack.version + $adapt)

  # 三、这台电脑上的 Antigravity
  $client = Get-ClientVersion
  if (-not $client) {
    Say '没在这台电脑上查到 Antigravity 的安装记录。'
    Say ('还没装的话，先去 Google 官网装好并打开一次：' + $GoogleDownload)
    Say '装在别的位置也没关系，后面会让你手动选。'
  } elseif ($Pack.max_client -and (Test-Newer $client $Pack.max_client)) {
    Say ('你的 Antigravity 是 ' + $client + '，比这份汉化适配的 ' + $Pack.max_client + ' 新。') 'Yellow'
    Say 'Google 刚更新的头几天可能对不上：对不上它会自己停下，不会弄坏 Antigravity。'
    Say '我们跟上以后，你再双击一次这个文件就行。'
  } else {
    Say ('检测到 Antigravity ' + $client + '。')
  }
  Write-Host ''

  # 四、等 Antigravity 退出
  Wait-ClientClosed

  # 五、解开
  $packDir = Expand-Pack $zip $Root $Pack.version
  $node  = Join-Path $packDir 'win启动\配套程序\node.exe'
  $entry = Join-Path $packDir '语言包\核心程序\scripts\start-local.mjs'

  # 六、汉化（交给汉化包自带的程序）
  $env:AGY_LANGUAGE_PACK        = Join-Path $packDir '语言包'
  $env:AGY_NO_STAR_PROMPT       = '1'
  $env:AGY_ONLINE_TRANSLATE     = 'off'
  $env:AGY_TITLE_AUTO_TRANSLATE = 'off'
  $env:AGY_PACK_AUTO_UPDATE     = 'ask'
  $env:AGY_AUTO_FOLLOW          = 'ask'
  try { & (Join-Path $env:SystemRoot 'System32\chcp.com') 65001 | Out-Null } catch { }
  Set-Location -LiteralPath (Join-Path $packDir 'win启动')

  if ($DryRun) {
    Say '自测模式：只验证到汉化前一步。'
    & $node '--version'
    if ($LASTEXITCODE -ne 0) { throw '运行程序没跑起来。' }
    & $node '--check' $entry
    if ($LASTEXITCODE -ne 0) { throw '汉化入口文件检查没过。' }
    Remove-OldPacks $Root $Pack.version
    Save-LastOkInfo $Root $Pack
    Say ('自测通过。汉化包位置：' + $packDir)
    Wait-Close
    exit 0
  }

  Set-FirstRunDefaults $node (Join-Path $packDir '语言包\核心程序')
  Say '开始汉化。中间如果问你问题，拿不准就直接按回车。'
  Write-Host ''
  $code = 1
  try {
    & $node $entry 'start'
    $code = $LASTEXITCODE
  } catch {
    throw '汉化程序没能启动，多半是被安全软件拦了。请在安全软件里点「允许」或设为信任，再重新双击。'
  }
  Write-Host ''
  if ($code -ne 0) {
    Say ('汉化没有完成（代码 ' + $code + '）。上面几行写了原因。') 'Yellow'
    Say '把这个窗口拍张照或截个图发给我们，我们帮你看。'
    Say $ContactLine
    Wait-Close
    exit 10
  }

  Remove-OldPacks $Root $Pack.version
  Save-LastOkInfo $Root $Pack
  Say '装好了。打开 Antigravity 就是中文。' 'Green'
  Say '· 以后 Google 更新、中文没了：再双击一次这个文件，它会自己换成最新的汉化。'
  Say '· 想切回英文：Antigravity 左上角菜单 →「汉化中心」里切换。'
  Say ('· 想彻底卸载汉化，双击这个文件：' + (Join-Path $packDir 'win启动\卸载汉化.bat'))
  Say ('· ' + $ContactLine)
  Wait-Close
  exit 0
}
catch {
  Stop-Install $_.Exception.Message
}
finally {
  if ($mutex) { try { $mutex.ReleaseMutex() } catch { }; try { $mutex.Dispose() } catch { } }
}
