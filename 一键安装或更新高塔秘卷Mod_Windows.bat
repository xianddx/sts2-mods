@echo off
@chcp 65001 >nul
@title Slay the Spire 2 - Codex of the Spire Auto-Installer
@set "__STS2_SELF=%~f0"
@set "__STS2_ARGS=%*"
@powershell -NoProfile -ExecutionPolicy Bypass -Command "$raw=[IO.File]::ReadAllText($env:__STS2_SELF,[Text.Encoding]::UTF8); $m='#_'+'PS_PAYLOAD_START_#'; $i=$raw.IndexOf($m); if($i -lt 0){throw 'Payload missing'}; Invoke-Expression $raw.Substring($i)"
@exit /b %errorlevel%
#_PS_PAYLOAD_START_#
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
try {
    [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
    [Console]::InputEncoding  = [System.Text.Encoding]::UTF8
} catch {}
try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor 3072
} catch {}

Add-Type -AssemblyName System.IO.Compression.FileSystem

$STS2_APP_ID = '2868840'
$BASELIB_WORKSHOP_ID = '3737335127'
$CANONICAL_MODS = @(
    'TenAncientsMod',
    'SpireOdysseyMod',
    'RepairerMod',
    'TaxidermistMod',
    'EpigrapherMod',
    'CinderkilnsMod',
    'PenumbraMod',
    'ApexAbyssMod',
    'AstralLineageMod'
)

$REPO_HOME = 'https://github.com/xianddx/sts2-mods'
$DEFAULT_RAW_BASE = "$REPO_HOME/raw/main"
if (-not [string]::IsNullOrWhiteSpace($env:STS2_RAW_BASE)) {
    $RAW_BASES = @($env:STS2_RAW_BASE.TrimEnd('/'), $DEFAULT_RAW_BASE)
} elseif (-not [string]::IsNullOrWhiteSpace($env:STS2_PROXY_PREFIX)) {
    $pfx = $env:STS2_PROXY_PREFIX.TrimEnd('/')
    $RAW_BASES = @("$pfx/$DEFAULT_RAW_BASE", $DEFAULT_RAW_BASE)
} else {
    $RAW_BASES = @($DEFAULT_RAW_BASE)
}
$script:PreferredBaseIndex = 0

function Write-Banner {
    Write-Host ''
    Write-Host '==========================================================================' -ForegroundColor Cyan
    Write-Host '   《杀戮尖塔 2 · 高塔秘卷》九部独立资料片 · 一键自动安装与增量更新工具' -ForegroundColor White
    Write-Host '   Codex of the Spire — Auto-Installer & Incremental Updater (Windows)' -ForegroundColor DarkCyan
    Write-Host '==========================================================================' -ForegroundColor Cyan
}

function Resolve-NormalizedModsDir([string]$InputPath) {
    if ([string]::IsNullOrWhiteSpace($InputPath)) { return $null }
    $p = $InputPath.Trim().Trim('"').Trim("'")
    if (-not (Test-Path -LiteralPath $p)) { return $null }
    $full = (Resolve-Path -LiteralPath $p).Path.TrimEnd('\', '/')
    $leaf = Split-Path -Path $full -Leaf

    if ($leaf -ieq 'mods' -and (Test-Path -LiteralPath (Join-Path (Split-Path -Path $full -Parent) 'SlayTheSpire2.exe'))) {
        return $full
    }
    if (Test-Path -LiteralPath (Join-Path $full 'SlayTheSpire2.exe')) {
        return (Join-Path $full 'mods')
    }
    $subGame = Join-Path $full 'steamapps\common\Slay the Spire 2'
    if (Test-Path -LiteralPath $subGame) {
        return (Join-Path $subGame 'mods')
    }
    $directCommon = Join-Path $full 'Slay the Spire 2'
    if (Test-Path -LiteralPath (Join-Path $directCommon 'SlayTheSpire2.exe')) {
        return (Join-Path $directCommon 'mods')
    }
    if ($leaf -ieq 'Slay the Spire 2') {
        return (Join-Path $full 'mods')
    }
    if ($leaf -ieq 'mods') {
        return $full
    }
    return $null
}

function Get-SteamLibraries {
    $roots = New-Object System.Collections.Generic.List[string]
    $regPaths = @(
        @{ Path = 'HKCU:\Software\Valve\Steam'; Name = 'SteamPath' },
        @{ Path = 'HKLM:\SOFTWARE\WOW6432Node\Valve\Steam'; Name = 'InstallPath' },
        @{ Path = 'HKLM:\SOFTWARE\Valve\Steam'; Name = 'InstallPath' }
    )
    foreach ($rp in $regPaths) {
        try {
            if (Test-Path -LiteralPath $rp.Path) {
                $val = (Get-ItemProperty -LiteralPath $rp.Path -ErrorAction SilentlyContinue).($rp.Name)
                if (-not [string]::IsNullOrWhiteSpace($val)) {
                    $norm = $val.Replace('/', '\').TrimEnd('\')
                    if ((Test-Path -LiteralPath $norm) -and (-not $roots.Contains($norm))) {
                        $roots.Add($norm)
                    }
                }
            }
        } catch {}
    }

    try {
        $drives = Get-PSDrive -PSProvider FileSystem -ErrorAction SilentlyContinue
        foreach ($d in $drives) {
            if (-not $d.Root) { continue }
            foreach ($rel in @('Program Files (x86)\Steam', 'Program Files\Steam', 'Steam', 'SteamLibrary', 'Games\Steam', 'Games\SteamLibrary')) {
                $cand = Join-Path $d.Root $rel
                if ((Test-Path -LiteralPath $cand) -and (-not $roots.Contains($cand))) {
                    $roots.Add($cand)
                }
            }
        }
    } catch {}

    $libs = New-Object System.Collections.Generic.List[string]
    foreach ($r in $roots) {
        if (-not $libs.Contains($r)) { $libs.Add($r) }
        $vdf = Join-Path $r 'steamapps\libraryfolders.vdf'
        if (Test-Path -LiteralPath $vdf) {
            try {
                $txt = [System.IO.File]::ReadAllText($vdf, [System.Text.Encoding]::UTF8)
                $matches = [regex]::Matches($txt, '"path"\s+"([^"]+)"')
                foreach ($m in $matches) {
                    $lp = $m.Groups[1].Value.Replace('\\', '\').Replace('/', '\').TrimEnd('\')
                    if ((Test-Path -LiteralPath $lp) -and (-not $libs.Contains($lp))) {
                        $libs.Add($lp)
                    }
                }
            } catch {}
        }
    }
    return $libs
}

function Find-Sts2Install([System.Collections.Generic.List[string]]$SteamLibs, [string]$ScriptDir) {
    if (-not [string]::IsNullOrWhiteSpace($env:STS2_MODS_DIR)) {
        $fromEnv = Resolve-NormalizedModsDir $env:STS2_MODS_DIR
        if ($fromEnv) { return @{ ModsDir = $fromEnv; SteamLib = $null } }
        return @{ ModsDir = $env:STS2_MODS_DIR; SteamLib = $null }
    }

    if (-not [string]::IsNullOrWhiteSpace($ScriptDir)) {
        $near = Resolve-NormalizedModsDir $ScriptDir
        if ($near) { return @{ ModsDir = $near; SteamLib = $null } }
        $parent = Split-Path -Path $ScriptDir -Parent
        if ($parent) {
            $nearParent = Resolve-NormalizedModsDir $parent
            if ($nearParent) { return @{ ModsDir = $nearParent; SteamLib = $null } }
        }
    }

    foreach ($lib in $SteamLibs) {
        $installFolder = 'Slay the Spire 2'
        $acf = Join-Path $lib "steamapps\appmanifest_$STS2_APP_ID.acf"
        if (Test-Path -LiteralPath $acf) {
            try {
                $acfTxt = [System.IO.File]::ReadAllText($acf, [System.Text.Encoding]::UTF8)
                $m = [regex]::Match($acfTxt, '"installdir"\s+"([^"]+)"')
                if ($m.Success -and (-not [string]::IsNullOrWhiteSpace($m.Groups[1].Value))) {
                    $installFolder = $m.Groups[1].Value
                }
            } catch {}
        }
        $gameDir = Join-Path $lib "steamapps\common\$installFolder"
        if ((Test-Path -LiteralPath (Join-Path $gameDir 'SlayTheSpire2.exe')) -or (Test-Path -LiteralPath $gameDir)) {
            return @{ ModsDir = (Join-Path $gameDir 'mods'); SteamLib = $lib }
        }
    }
    return @{ ModsDir = $null; SteamLib = $null }
}

function Select-ModsDirInteractive([string]$CurrentModsDir) {
    Write-Host ''
    Write-Host '请选择《杀戮尖塔 2》(Slay the Spire 2) 游戏目录（正在打开文件夹选择窗口，也可在下方直接粘贴路径）：' -ForegroundColor Yellow
    try {
        Add-Type -AssemblyName System.Windows.Forms -ErrorAction Stop
        $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
        $dlg.Description = '请选择 Slay the Spire 2 游戏根目录（例如 ...\steamapps\common\Slay the Spire 2）或其下的 mods 文件夹'
        $dlg.ShowNewFolderButton = $true
        if ($CurrentModsDir -and (Test-Path -LiteralPath $CurrentModsDir)) {
            $dlg.SelectedPath = $CurrentModsDir
        }
        $topForm = New-Object System.Windows.Forms.Form
        $topForm.TopMost = $true
        $res = $dlg.ShowDialog($topForm)
        $topForm.Dispose()
        if ($res -eq [System.Windows.Forms.DialogResult]::OK -and (-not [string]::IsNullOrWhiteSpace($dlg.SelectedPath))) {
            $norm = Resolve-NormalizedModsDir $dlg.SelectedPath
            if ($norm) { return $norm }
            return (Join-Path $dlg.SelectedPath 'mods')
        }
    } catch {}

    $manual = Read-Host '请粘贴《杀戮尖塔 2》游戏目录或 mods 目录完整路径（直接回车取消）'
    if ([string]::IsNullOrWhiteSpace($manual)) { return $CurrentModsDir }
    $normManual = Resolve-NormalizedModsDir $manual
    if ($normManual) { return $normManual }
    $clean = $manual.Trim().Trim('"').Trim("'")
    if ((Split-Path -Path $clean -Leaf) -ieq 'mods') { return $clean }
    return (Join-Path $clean 'mods')
}

function Test-BaseLibInstalled([string]$ModsDir, [System.Collections.Generic.List[string]]$SteamLibs) {
    $candidates = New-Object System.Collections.Generic.List[string]
    if ($ModsDir) {
        $candidates.Add((Join-Path $ModsDir 'BaseLib\BaseLib.json'))
        try {
            $gameRoot = Split-Path -Path $ModsDir -Parent
            $commonDir = Split-Path -Path $gameRoot -Parent
            $steamApps = Split-Path -Path $commonDir -Parent
            if ($steamApps) {
                $candidates.Add((Join-Path $steamApps "workshop\content\$STS2_APP_ID\$BASELIB_WORKSHOP_ID\BaseLib\BaseLib.json"))
            }
        } catch {}
    }
    foreach ($lib in $SteamLibs) {
        $candidates.Add((Join-Path $lib "steamapps\workshop\content\$STS2_APP_ID\$BASELIB_WORKSHOP_ID\BaseLib\BaseLib.json"))
    }
    foreach ($c in $candidates) {
        if (Test-Path -LiteralPath $c) {
            try {
                $j = [System.IO.File]::ReadAllText($c, [System.Text.Encoding]::UTF8) | ConvertFrom-Json
                return @{ Installed = $true; Version = [string]$j.version; Path = $c }
            } catch {
                return @{ Installed = $true; Version = '已安装'; Path = $c }
            }
        }
    }
    return @{ Installed = $false; Version = $null; Path = $null }
}

function Get-OrderedBaseIndexes {
    $order = New-Object System.Collections.Generic.List[int]
    $order.Add($script:PreferredBaseIndex)
    for ($i = 0; $i -lt $RAW_BASES.Count; $i++) {
        if (-not $order.Contains($i)) { $order.Add($i) }
    }
    return $order
}

function Fetch-RemoteManifest([string]$ScriptDir) {
    if (-not [string]::IsNullOrWhiteSpace($env:STS2_MANIFEST_FILE) -and (Test-Path -LiteralPath $env:STS2_MANIFEST_FILE)) {
        $rawLocal = [System.IO.File]::ReadAllText($env:STS2_MANIFEST_FILE, [System.Text.Encoding]::UTF8)
        return ($rawLocal | ConvertFrom-Json)
    }
    foreach ($idx in (Get-OrderedBaseIndexes)) {
        $base = $RAW_BASES[$idx]
        $ts = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
        $sep = $(if ($base.Contains('?')) { '&' } else { '?' })
        $url = "$base/VERSION_MANIFEST.json${sep}t=$ts"
        try {
            $req = [System.Net.HttpWebRequest]::Create($url)
            $req.AllowAutoRedirect = $true
            $req.Timeout = 15000
            $req.ReadWriteTimeout = 15000
            $req.UserAgent = 'STS2-Codex-AutoInstaller/1.0'
            $resp = $req.GetResponse()
            try {
                $ms = New-Object System.IO.MemoryStream
                $resp.GetResponseStream().CopyTo($ms)
                $jsonStr = [System.Text.Encoding]::UTF8.GetString($ms.ToArray())
                $parsed = $jsonStr | ConvertFrom-Json
                if ($parsed -and $parsed.mods) {
                    $script:PreferredBaseIndex = $idx
                    return $parsed
                }
            } finally {
                $resp.Close()
            }
        } catch {
            continue
        }
    }
    if ($ScriptDir) {
        $localManifest = Join-Path $ScriptDir 'VERSION_MANIFEST.json'
        if (Test-Path -LiteralPath $localManifest) {
            return ([System.IO.File]::ReadAllText($localManifest, [System.Text.Encoding]::UTF8) | ConvertFrom-Json)
        }
    }
    throw '无法连接至 GitHub 获取 VERSION_MANIFEST.json，请检查网络连接（或配置 $env:STS2_PROXY_PREFIX 加速前缀）后重试。'
}

function Get-FileSha256([string]$FilePath) {
    $sha = [System.Security.Cryptography.SHA256]::Create()
    try {
        $fs = [System.IO.File]::OpenRead($FilePath)
        try {
            $hashBytes = $sha.ComputeHash($fs)
            return ([BitConverter]::ToString($hashBytes).Replace('-', '').ToLowerInvariant())
        } finally {
            $fs.Close()
        }
    } finally {
        $sha.Dispose()
    }
}

function Download-VerifiedZip([string]$ZipName, [long]$ExpectedSize, [string]$ExpectedSha256, [string]$DestZip, [string]$ScriptDir) {
    $localCandidates = @()
    if ($ScriptDir) {
        $localCandidates += (Join-Path $ScriptDir $ZipName)
        $localCandidates += (Join-Path (Join-Path $ScriptDir 'releases') $ZipName)
    }
    foreach ($lc in $localCandidates) {
        if (Test-Path -LiteralPath $lc) {
            $actualHash = Get-FileSha256 $lc
            if ($actualHash -ieq $ExpectedSha256) {
                Write-Host "  [本地缓存命中] 已直接复用同目录校验通过的 $ZipName" -ForegroundColor Green
                Copy-Item -LiteralPath $lc -Destination $DestZip -Force
                return
            }
        }
    }

    $encodedName = [System.Uri]::EscapeDataString($ZipName)
    $lastErr = ''
    foreach ($idx in (Get-OrderedBaseIndexes)) {
        $base = $RAW_BASES[$idx]
        $url = "$base/releases/$encodedName"
        $hostLabel = ([System.Uri]$base).Host
        try {
            if (Test-Path -LiteralPath $DestZip) { Remove-Item -LiteralPath $DestZip -Force -ErrorAction SilentlyContinue }
            $req = [System.Net.HttpWebRequest]::Create($url)
            $req.AllowAutoRedirect = $true
            $req.Timeout = 20000
            $req.ReadWriteTimeout = 30000
            $req.UserAgent = 'STS2-Codex-AutoInstaller/1.0'
            $resp = $req.GetResponse()
            try {
                $total = if ($resp.ContentLength -gt 0) { $resp.ContentLength } elseif ($ExpectedSize -gt 0) { $ExpectedSize } else { 0 }
                $inStream = $resp.GetResponseStream()
                $outStream = [System.IO.File]::Create($DestZip)
                try {
                    $buf = New-Object byte[] 65536
                    $readTotal = 0L
                    $sw = [System.Diagnostics.Stopwatch]::StartNew()
                    while (($n = $inStream.Read($buf, 0, $buf.Length)) -gt 0) {
                        $outStream.Write($buf, 0, $n)
                        $readTotal += $n
                        if ($sw.ElapsedMilliseconds -ge 180) {
                            $mbDone = $readTotal / 1MB
                            if ($total -gt 0) {
                                $pct = [Math]::Min(100, [int](($readTotal * 100) / $total))
                                $mbAll = $total / 1MB
                                Write-Host ("`r  ↓ 正在下载 [{0}]: {1:N2} / {2:N2} MB ({3}%)    " -f $hostLabel, $mbDone, $mbAll, $pct) -NoNewline -ForegroundColor Cyan
                            } else {
                                Write-Host ("`r  ↓ 正在下载 [{0}]: {1:N2} MB    " -f $hostLabel, $mbDone) -NoNewline -ForegroundColor Cyan
                            }
                            $sw.Restart()
                        }
                    }
                    Write-Host ("`r  ↓ 下载完成 [{0}]: {1:N2} MB                          " -f $hostLabel, ($readTotal / 1MB)) -ForegroundColor DarkCyan
                } finally {
                    $outStream.Close()
                    $inStream.Close()
                }
            } finally {
                $resp.Close()
            }

            if (-not [string]::IsNullOrWhiteSpace($ExpectedSha256)) {
                $gotHash = Get-FileSha256 $DestZip
                if ($gotHash -ine $ExpectedSha256) {
                    $lastErr = "SHA-256 校验不一致 (期望 $($ExpectedSha256.Substring(0,12))，实际 $($gotHash.Substring(0,12)))"
                    Write-Host "  ⚠️ 节点 [$hostLabel] 返回文件校验不匹配，尝试备用源..." -ForegroundColor Yellow
                    continue
                }
            }
            $script:PreferredBaseIndex = $idx
            return
        } catch {
            $lastErr = $_.Exception.Message
            Write-Host ""
            Write-Host "  ⚠️ 节点 [$hostLabel] 下载中断：$lastErr" -ForegroundColor Yellow
            continue
        }
    }
    throw "下载 $ZipName 失败（$lastErr）"
}

function Get-LocalModStatus([string]$ModsDir, [string]$ModId, [string]$RemoteVer) {
    if (-not $ModsDir) { return @{ State = 'missing'; LocalVer = $null } }
    $mDir = Join-Path $ModsDir $ModId
    $jPath = Join-Path $mDir "$ModId.json"
    $dPath = Join-Path $mDir "$ModId.dll"
    $pPath = Join-Path $mDir "$ModId.pck"
    if (-not (Test-Path -LiteralPath $jPath)) {
        return @{ State = 'missing'; LocalVer = $null }
    }
    $localVer = '?'
    try {
        $jObj = [System.IO.File]::ReadAllText($jPath, [System.Text.Encoding]::UTF8) | ConvertFrom-Json
        if ($jObj.version) { $localVer = [string]$jObj.version }
    } catch {}
    if ((-not (Test-Path -LiteralPath $dPath)) -or (-not (Test-Path -LiteralPath $pPath))) {
        return @{ State = 'broken'; LocalVer = $localVer }
    }
    if ($localVer -eq $RemoteVer) {
        return @{ State = 'latest'; LocalVer = $localVer }
    }
    return @{ State = 'outdated'; LocalVer = $localVer }
}

function Parse-IndexSelection([string]$Text, [int]$MaxIndex) {
    $sel = New-Object System.Collections.Generic.List[int]
    $tokens = $Text -split '[\s,，、;；]+'
    foreach ($t in $tokens) {
        if ([string]::IsNullOrWhiteSpace($t)) { continue }
        if ($t -match '^(\d+)-(\d+)$') {
            $a = [int]$Matches[1]; $b = [int]$Matches[2]
            if ($a -gt $b) { $tmp = $a; $a = $b; $b = $tmp }
            for ($k = $a; $k -le $b; $k++) {
                if ($k -ge 1 -and $k -le $MaxIndex -and (-not $sel.Contains($k))) { $sel.Add($k) }
            }
        } elseif ($t -match '^\d+$') {
            $v = [int]$t
            if ($v -ge 1 -and $v -le $MaxIndex -and (-not $sel.Contains($v))) { $sel.Add($v) }
        }
    }
    return $sel
}

function Ensure-GameNotRunning([bool]$AutoYes) {
    while ($true) {
        $procs = Get-Process -Name 'SlayTheSpire2' -ErrorAction SilentlyContinue
        if (-not $procs) { return }
        if ($AutoYes) {
            throw '检测到《杀戮尖塔 2》(SlayTheSpire2.exe) 正在运行！请先退出游戏后再运行一键安装/更新。'
        }
        Write-Host ''
        Write-Host '⚠️ 检测到《杀戮尖塔 2》正在运行！为防止 .dll / .pck 被系统占用导致覆盖失败，请先退出游戏。' -ForegroundColor Yellow
        $null = Read-Host '退出游戏后，请按 [回车] 继续检查'
    }
}

function Open-BaseLibWorkshopInSteam {
    try {
        Start-Process ("steam:" + "//url/CommunityFilePage/" + $BASELIB_WORKSHOP_ID)
    } catch {
        Write-Host "请在 Steam 客户端《杀戮尖塔 2》创意工坊中搜索并订阅 BaseLib (工坊编号: $BASELIB_WORKSHOP_ID)。" -ForegroundColor Yellow
    }
}

function Invoke-CodexInstaller {
    $isLauncherBat = -not [string]::IsNullOrWhiteSpace($env:__STS2_SELF)
    $autoYes = ($env:STS2_YES -eq '1') -or ($env:STS2_YES -ieq 'true')
    if (-not [string]::IsNullOrWhiteSpace($env:__STS2_ARGS)) {
        if ($env:__STS2_ARGS -match '(^|\s)(-y|--yes|-Auto|-Yes)(\s|$)') { $autoYes = $true }
    }

    $scriptDir = $null
    if ($isLauncherBat) {
        $scriptDir = Split-Path -Path $env:__STS2_SELF -Parent
    } elseif ($PSScriptRoot) {
        $scriptDir = $PSScriptRoot
    }

    Write-Banner
    Write-Host '正在获取《高塔秘卷》云端最新版本清单 (VERSION_MANIFEST.json)...' -ForegroundColor Gray
    $manifest = Fetch-RemoteManifest -ScriptDir $scriptDir
    $minGame = if ($manifest.min_game_version) { $manifest.min_game_version } else { '0.115.0' }
    $minBl   = if ($manifest.min_baselib_version) { $manifest.min_baselib_version } else { '3.4.9' }

    $steamLibs = Get-SteamLibraries
    $detected  = Find-Sts2Install -SteamLibs $steamLibs -ScriptDir $scriptDir
    $modsDir   = $detected.ModsDir

    if (-not $modsDir) {
        if ($autoYes) {
            throw '未能自动定位《杀戮尖塔 2》Steam 安装目录。请先设置环境变量 $env:STS2_MODS_DIR="你的游戏路径\mods"，或去掉 $env:STS2_YES=1 进入交互选目录模式。'
        }
        Write-Host '⚠️ 未在默认 Steam 库路径中自动找到《杀戮尖塔 2》。' -ForegroundColor Yellow
        $modsDir = Select-ModsDirInteractive -CurrentModsDir $null
        if (-not $modsDir) {
            Write-Host '已取消安装。' -ForegroundColor Yellow
            return
        }
    }

    $orderedIds = New-Object System.Collections.Generic.List[string]
    foreach ($m in $CANONICAL_MODS) {
        if ($manifest.mods.PSObject.Properties.Name -contains $m) { $orderedIds.Add($m) }
    }
    foreach ($p in $manifest.mods.PSObject.Properties.Name) {
        if (-not $orderedIds.Contains($p)) { $orderedIds.Add($p) }
    }

    while ($true) {
        $blInfo = Test-BaseLibInstalled -ModsDir $modsDir -SteamLibs $steamLibs
        Write-Host ''
        Write-Host ("📂 目标安装目录 : {0}" -f $modsDir) -ForegroundColor Green
        Write-Host ("🎮 适配游戏版本 : Slay the Spire 2 v{0}+" -f $minGame) -ForegroundColor Gray
        if ($blInfo.Installed) {
            Write-Host ("🧩 前置 BaseLib : 已就绪 ({0})" -f $blInfo.Version) -ForegroundColor Green
        } else {
            Write-Host ("🧩 前置 BaseLib : 未检测到（除《先古归途》免前置外，其余 8 部需在 Steam 创意工坊订阅 BaseLib >= v{0}）" -f $minBl) -ForegroundColor Yellow
        }
        Write-Host ''
        Write-Host '序号  资料片名称                          本地状态          最新版本    包体积     依赖' -ForegroundColor Cyan
        Write-Host '----  ----------------------------------  ----------------  ----------  ---------  ------------' -ForegroundColor DarkGray

        $pendingIndexes = New-Object System.Collections.Generic.List[int]
        for ($i = 0; $i -lt $orderedIds.Count; $i++) {
            $mid  = $orderedIds[$i]
            $meta = $manifest.mods.$mid
            $idx  = $i + 1
            $ver  = [string]$meta.version
            $name = [string]$meta.name_zh
            $mb   = if ($meta.size_bytes) { "{0:N2} MB" -f ([double]$meta.size_bytes / 1MB) } else { '-' }
            $dep  = if ($meta.requires_baselib -eq $false) { '免前置原生' } else { "BaseLib>=$minBl" }
            $st   = Get-LocalModStatus -ModsDir $modsDir -ModId $mid -RemoteVer $ver

            $padName = $name
            $dispLen = 0
            foreach ($ch in $name.ToCharArray()) {
                $dispLen += $(if ([int]$ch -gt 127) { 2 } else { 1 })
            }
            if ($dispLen -lt 34) { $padName = $name + (' ' * (34 - $dispLen)) }

            switch ($st.State) {
                'latest' {
                    $stTxt = "已是最新 v$($st.LocalVer)"
                    $color = 'Green'
                }
                'outdated' {
                    $stTxt = "可更新 v$($st.LocalVer)"
                    $color = 'Yellow'
                    $pendingIndexes.Add($idx)
                }
                'broken' {
                    $stTxt = '文件残缺(待修复)'
                    $color = 'Red'
                    $pendingIndexes.Add($idx)
                }
                default {
                    $stTxt = '未安装'
                    $color = 'Gray'
                    $pendingIndexes.Add($idx)
                }
            }
            $stPad = $stTxt
            $stLen = 0
            foreach ($ch in $stTxt.ToCharArray()) {
                $stLen += $(if ([int]$ch -gt 127) { 2 } else { 1 })
            }
            if ($stLen -lt 16) { $stPad = $stTxt + (' ' * (16 - $stLen)) }

            Write-Host (" [{0}]  {1}  " -f $idx, $padName) -NoNewline -ForegroundColor White
            Write-Host ("{0}  " -f $stPad) -NoNewline -ForegroundColor $color
            Write-Host ("{0,-10}  {1,9}  {2}" -f "v$ver", $mb, $dep) -ForegroundColor Gray
        }

        $targetIndexes = New-Object System.Collections.Generic.List[int]
        if ($autoYes) {
            if ($pendingIndexes.Count -eq 0) {
                Write-Host ''
                Write-Host '🎉 全部 9 部资料片均已是最新版本，无需重复下载！' -ForegroundColor Green
                return
            }
            $targetIndexes = $pendingIndexes
            Write-Host ''
            Write-Host ("🚀 自动模式：即将一键下载并安装/更新 {0} 部资料片..." -f $targetIndexes.Count) -ForegroundColor Cyan
        } else {
            Write-Host ''
            if ($pendingIndexes.Count -gt 0) {
                Write-Host ("👉 直接按 [回车] : 一键下载并安装/更新全部 {0} 部待装或待更模组（已最新自动跳过）" -f $pendingIndexes.Count) -ForegroundColor Green
            } else {
                Write-Host '👉 全部 9 部模组均已是最新版！直接按 [回车] 可直接退出，或输入 [F] 强制重装校验' -ForegroundColor Green
            }
            Write-Host '   输入序号      : 按需选装/更新指定模组（例如输入 1 3 9 或 1,6-9）' -ForegroundColor Gray
            Write-Host '   输入 [F]      : 强制重新下载校验并覆盖全部 9 部模组' -ForegroundColor Gray
            Write-Host '   输入 [P]      : 更改《杀戮尖塔 2》安装目录    输入 [B] : 唤起 Steam 打开 BaseLib 订阅页' -ForegroundColor Gray
            Write-Host '   输入 [U]      : 卸载指定模组                  输入 [Q] : 退出工具' -ForegroundColor Gray
            Write-Host ''
            $choice = (Read-Host '请输入指令并按回车').Trim()

            if ([string]::IsNullOrWhiteSpace($choice)) {
                if ($pendingIndexes.Count -eq 0) {
                    Write-Host '全部模组已是最新状态，祝攀塔愉快！' -ForegroundColor Green
                    return
                }
                $targetIndexes = $pendingIndexes
            } elseif ($choice -ieq 'Q') {
                Write-Host '已退出安装工具。' -ForegroundColor Gray
                return
            } elseif ($choice -ieq 'P') {
                $newDir = Select-ModsDirInteractive -CurrentModsDir $modsDir
                if ($newDir) { $modsDir = $newDir }
                continue
            } elseif ($choice -ieq 'B') {
                Write-Host '正在唤起 Steam 客户端打开 BaseLib 创意工坊页面...' -ForegroundColor Cyan
                Open-BaseLibWorkshopInSteam
                continue
            } elseif ($choice -ieq 'U') {
                $uInput = Read-Host '请输入要卸载的模组序号（如 2 5，直接回车取消）'
                $uList = Parse-IndexSelection -Text $uInput -MaxIndex $orderedIds.Count
                if ($uList.Count -gt 0) {
                    Ensure-GameNotRunning -AutoYes $false
                    foreach ($ui in $uList) {
                        $umid = $orderedIds[$ui - 1]
                        $upath = Join-Path $modsDir $umid
                        if (Test-Path -LiteralPath $upath) {
                            Remove-Item -LiteralPath $upath -Recurse -Force
                            Write-Host ("  🗑️ 已卸载 {0} ({1})" -f $manifest.mods.$umid.name_zh, $umid) -ForegroundColor Yellow
                        }
                    }
                }
                continue
            } elseif ($choice -ieq 'F' -or $choice -ieq 'A' -or $choice -ieq 'ALL') {
                for ($k = 1; $k -le $orderedIds.Count; $k++) { $targetIndexes.Add($k) }
            } else {
                $targetIndexes = Parse-IndexSelection -Text $choice -MaxIndex $orderedIds.Count
                if ($targetIndexes.Count -eq 0) {
                    Write-Host '⚠️ 未识别的输入，请直接按回车或输入 1~9 序号。' -ForegroundColor Yellow
                    continue
                }
            }
        }

        Ensure-GameNotRunning -AutoYes $autoYes
        if (-not (Test-Path -LiteralPath $modsDir)) {
            $null = New-Item -ItemType Directory -Path $modsDir -Force
        }

        $tmpRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("sts2_codex_" + [Guid]::NewGuid().ToString('N').Substring(0, 8))
        $null = New-Item -ItemType Directory -Path $tmpRoot -Force

        $installedCount = 0
        $needsBaseLibInstalled = $false
        try {
            $step = 0
            foreach ($ti in $targetIndexes) {
                $step++
                $mid  = $orderedIds[$ti - 1]
                $meta = $manifest.mods.$mid
                $ver  = [string]$meta.version
                $zName = if ($meta.zip_file) { [string]$meta.zip_file } else { "$($meta.zip_prefix)_v$ver.zip" }
                $expectedBytes = if ($meta.size_bytes) { [long]$meta.size_bytes } else { 0L }
                $expectedHash  = if ($meta.sha256) { [string]$meta.sha256 } else { '' }
                if ($meta.requires_baselib -ne $false) { $needsBaseLibInstalled = $true }

                Write-Host ''
                Write-Host ("[{0}/{1}] 正在处理《{2}》({3} v{4})..." -f $step, $targetIndexes.Count, $meta.name_zh, $mid, $ver) -ForegroundColor White

                $zipTmp = Join-Path $tmpRoot $zName
                $extTmp = Join-Path $tmpRoot ("extract_" + $mid)
                if (Test-Path -LiteralPath $extTmp) { Remove-Item -LiteralPath $extTmp -Recurse -Force }

                Download-VerifiedZip -ZipName $zName -ExpectedSize $expectedBytes -ExpectedSha256 $expectedHash -DestZip $zipTmp -ScriptDir $scriptDir

                [System.IO.Compression.ZipFile]::ExtractToDirectory($zipTmp, $extTmp)
                $srcModFolder = Join-Path $extTmp $mid
                if (-not (Test-Path -LiteralPath (Join-Path $srcModFolder "$mid.dll"))) {
                    throw "压缩包 $zName 解压结构异常，未找到 $mid\$mid.dll"
                }

                $dstModFolder = Join-Path $modsDir $mid
                if (-not (Test-Path -LiteralPath $dstModFolder)) {
                    $null = New-Item -ItemType Directory -Path $dstModFolder -Force
                }
                foreach ($item in (Get-ChildItem -LiteralPath $srcModFolder -Force)) {
                    Copy-Item -LiteralPath $item.FullName -Destination (Join-Path $dstModFolder $item.Name) -Recurse -Force
                }
                Remove-Item -LiteralPath $zipTmp -Force -ErrorAction SilentlyContinue
                Remove-Item -LiteralPath $extTmp -Recurse -Force -ErrorAction SilentlyContinue

                Write-Host ("  ✅ 已安装/更新至: {0} (SHA-256 校验通过)" -f $dstModFolder) -ForegroundColor Green
                $installedCount++
            }
        } finally {
            if (Test-Path -LiteralPath $tmpRoot) {
                Remove-Item -LiteralPath $tmpRoot -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        Write-Host ''
        Write-Host '==========================================================================' -ForegroundColor Green
        Write-Host ("🎉 大功告成！已成功安装/更新 {0} 部资料片至：" -f $installedCount) -ForegroundColor Green
        Write-Host ("   {0}" -f $modsDir) -ForegroundColor White
        Write-Host '   （存档、图鉴、时间线进度及自定义 .cfg 配置均已无损保留）' -ForegroundColor Gray
        Write-Host '==========================================================================' -ForegroundColor Green

        $blAfter = Test-BaseLibInstalled -ModsDir $modsDir -SteamLibs $steamLibs
        if ($needsBaseLibInstalled -and (-not $blAfter.Installed)) {
            Write-Host ''
            Write-Host ("💡 重要提示：当前系统尚未检测到前置依赖 BaseLib (需 v{0}+)。" -f $minBl) -ForegroundColor Yellow
            Write-Host "   请在 Steam 创意工坊订阅并启用 BaseLib（创意工坊编号: $BASELIB_WORKSHOP_ID）。" -ForegroundColor Yellow
            if (-not $autoYes) {
                $openBl = (Read-Host '是否现在直接唤起 Steam 客户端打开 BaseLib 订阅页？[Y/n]').Trim()
                if ([string]::IsNullOrWhiteSpace($openBl) -or $openBl -ieq 'Y' -or $openBl -ieq 'YES') {
                    Open-BaseLibWorkshopInSteam
                }
            }
        }
        return
    }
}

try {
    Invoke-CodexInstaller
} catch {
    Write-Host ''
    Write-Host ("❌ 执行出错：{0}" -f $_.Exception.Message) -ForegroundColor Red
    if (-not [string]::IsNullOrWhiteSpace($env:__STS2_SELF) -and ($env:STS2_YES -ne '1')) {
        Write-Host ''
        $null = Read-Host '按 [回车] 关闭窗口'
    }
    exit 1
}

if (-not [string]::IsNullOrWhiteSpace($env:__STS2_SELF) -and ($env:STS2_YES -ne '1')) {
    Write-Host ''
    $null = Read-Host '全部操作已完成，按 [回车] 关闭窗口'
}
