#requires -Version 7.0
[CmdletBinding()]
param(
    [switch]$CheckOnly,
    [switch]$ResolveOnly,
    [switch]$NoBuild,
    [switch]$NoInstall,
    [switch]$Force,
    [switch]$NoLaunch,
    [switch]$RegisterTask,
    [switch]$UnregisterTask,
    [switch]$SetPassword,
    [switch]$SetGitHubToken,
    [switch]$Publish,
    [switch]$DraftRelease,
    [string]$GitHubRepo = "DanyaVoredom/DanyExternal-Releases",
    [string]$GitHubApi = "https://api.github.com",
    [string]$GitHubToken = $env:GITHUB_TOKEN,
    [string]$GitHubTokenFile = "",
    [string]$TaskName = "VKMusicModAutoUpdate",
    [string]$TaskTime = "10:00",
    [string]$SourcePage = "https://norobot.ru/vk-music/",
    [string]$ApkUrl = "",
    [string]$MirrorUrlTemplate = "https://github.com/DanyaVoredom/DanyExternal-Releases/releases/download/base-{version}/VK_Music_{version}.apk",
    [string]$ExpectedVersion = "",
    [string]$DownloadDir = "",
    [string]$BuildTools = "C:\Android\Sdk\build-tools\36.1.0",
    [string]$ApkToolJar = "C:\Windows\apktool.jar",
    [string]$KeyAlias = "vkmpatch",
    [string]$ModRevision = $env:VKM_MOD_REVISION,
    [string]$Package = "com.uma.musicvk",
    [string]$PatchedPackage = "com.uma.musicvk.patched",
    [string]$SignerSha256 = "59f04db2cce0467ef340ba22aeddebb49b6be80bb2be6fa6982467358fcdcc5a",
    [string]$KsPass = $env:VKM_KS_PASS,
    [string]$KsPassFile = "",
    [int]$DownloadRetries = 3,
    [int]$WaitDeviceSeconds = 0
)

$ErrorActionPreference = "Stop"
$Root = $PSScriptRoot
if (-not $DownloadDir) { $DownloadDir = $Root }
if (-not $KsPassFile) { $KsPassFile = Join-Path $Root "patch.kspass" }
if (-not $GitHubTokenFile) { $GitHubTokenFile = Join-Path $Root "github.token" }
$LogDir = Join-Path $Root "logs"
$LogPath = Join-Path $LogDir "update.log"
$BuildDir = Join-Path $Root "build"
$BuiltApk = Join-Path $BuildDir "VK_Music_patched.apk"
if (-not $ModRevision) { $ModRevision = "0" }
if ($ModRevision -notmatch "^\d+$") { throw "ModRevision must be an integer" }
if ($DownloadRetries -lt 1) { $DownloadRetries = 1 }

New-Item -ItemType Directory -Path $LogDir -Force | Out-Null
New-Item -ItemType Directory -Path $DownloadDir -Force | Out-Null

function Write-Log {
    param([string]$Message, [string]$Level = "INFO")
    $line = "{0} [{1}] {2}" -f (Get-Date -Format "yyyy-MM-dd HH:mm:ss"), $Level, $Message
    Write-Host $line
    Add-Content -LiteralPath $LogPath -Value $line -Encoding utf8
}

function Get-ToolPath {
    param([string]$Name)
    if ($IsWindows) {
        foreach ($ext in @(".exe", ".bat", ".cmd", "")) {
            $candidate = Join-Path $BuildTools "$Name$ext"
            if (Test-Path -LiteralPath $candidate) { return $candidate }
        }
        return (Join-Path $BuildTools "$Name.exe")
    }
    return (Join-Path $BuildTools $Name)
}

function Get-ApkInfo {
    param([string]$Path)
    $aapt = Get-ToolPath "aapt"
    if (-not (Test-Path -LiteralPath $aapt)) { throw "aapt not found: $aapt" }
    $badging = & $aapt dump badging $Path 2>$null
    if ($LASTEXITCODE -ne 0) { throw "aapt failed for $Path" }
    $line = $badging | Where-Object { $_ -like "package:*" } | Select-Object -First 1
    if (-not $line) { throw "aapt did not report package metadata for $Path" }
    $match = [regex]::Match($line, "name='([^']+)'\s+versionCode='([^']+)'\s+versionName='([^']+)'")
    if (-not $match.Success) { throw "cannot parse aapt output for $Path" }
    return [pscustomobject]@{
        Package = $match.Groups[1].Value
        VersionCode = [int]$match.Groups[2].Value
        VersionName = $match.Groups[3].Value
    }
}

function Get-ApkSigner {
    param([string]$Path)
    $apksigner = Get-ToolPath "apksigner"
    if (-not (Test-Path -LiteralPath $apksigner)) { throw "apksigner not found: $apksigner" }
    $output = & $apksigner verify --print-certs $Path 2>&1
    if ($LASTEXITCODE -ne 0) { throw "apksigner rejected $Path" }
    $text = $output -join "`n"
    $match = [regex]::Match($text, "SHA-256 digest:\s*((?:[0-9a-fA-F]{2}:){31}[0-9a-fA-F]{2}|[0-9a-fA-F]{64})")
    if (-not $match.Success) {
        Write-Log "apksigner output: $text"
        throw "cannot read signer certificate from $Path"
    }
    return $match.Groups[1].Value.Replace(":", "").ToLowerInvariant()
}

function Get-MirrorUrl {
    param([string]$Version)
    if (-not $MirrorUrlTemplate) { return "" }
    return $MirrorUrlTemplate.Replace("{version}", $Version)
}

function Get-DisplayUrl {
    param([string]$Url)
    if (-not $Url) { return "" }
    try {
        $builder = [uriBuilder]::new([uri]$Url)
        $builder.UserName = ""
        $builder.Password = ""
        $builder.Query = ""
        $builder.Fragment = ""
        return $builder.Uri.AbsoluteUri
    }
    catch {
        return "<invalid-url>"
    }
}

function Get-DownloadError {
    param($Exception, [string]$Url)
    if (-not $Exception) { return "unknown error" }
    $message = $Exception.Message
    if ($Exception.InnerException -and $Exception.InnerException.Message) {
        $message = $Exception.InnerException.Message
    }
    $message = ($message -replace "<[^>]+>", " ")
    $message = ($message -replace "\s+", " ").Trim()
    if ($Url) { $message = $message.Replace($Url, (Get-DisplayUrl $Url)) }
    $message = $message -replace '(https?://)[^\s/?#]+@', '$1'
    $message = $message -replace '(https?://[^\s?#]+)\?[^\s]*', '$1'
    if (-not $message) { return $Exception.GetType().Name }
    if ($message.Length -gt 180) { $message = $message.Substring(0, 177) + "..." }
    return $message
}

function Invoke-SourceResolver {
    param([string]$Version)
    $python = Get-Command python -ErrorAction SilentlyContinue
    $pythonArguments = @()
    if (-not $python) { $python = Get-Command python3 -ErrorAction SilentlyContinue }
    if (-not $python) {
        $py = Get-Command py -ErrorAction SilentlyContinue
        if ($py) {
            $python = $py
            $pythonArguments = @("-3")
        }
    }
    if (-not $python) { throw "python not found; required to resolve APK sources" }
    $jsonPath = Join-Path ([IO.Path]::GetTempPath()) ("vk-apk-sources-{0}.json" -f [guid]::NewGuid().ToString("N"))
    $errorPath = "$jsonPath.err"
    $arguments = @(
        (Join-Path $Root "apk_sources.py"), "resolve", "--json-out", $jsonPath,
        "--package", $Package,
        "--source-page", $SourcePage,
        "--mirror-url-template", $MirrorUrlTemplate
    )
    if ($Version) { $arguments += @("--version", $Version) }
    try {
        $output = & $python.Source @pythonArguments @arguments 2> $errorPath
        if ($LASTEXITCODE -ne 0) {
            $message = if (Test-Path -LiteralPath $errorPath) {
                Get-Content -LiteralPath $errorPath -Raw
            }
            else {
                $output | Out-String
            }
            $message = (($message -replace "\s+", " ").Trim())
            if ($message.Length -gt 600) { $message = $message.Substring(0, 597) + "..." }
            $versionText = if ($Version) { " for VK Music $Version" } else { "" }
            $sourceText = Get-DisplayUrl $SourcePage
            throw ("source resolution failed${versionText} from ${sourceText}: $message")
        }
        if (-not (Test-Path -LiteralPath $jsonPath)) {
            throw "source resolver produced no JSON"
        }
        $json = Get-Content -LiteralPath $jsonPath -Raw
        try {
            return ($json | ConvertFrom-Json)
        }
        catch {
            throw "source resolver returned invalid JSON"
        }
    }
    finally {
        Remove-Item -LiteralPath $jsonPath -Force -ErrorAction SilentlyContinue
        Remove-Item -LiteralPath $errorPath -Force -ErrorAction SilentlyContinue
    }
}

function Get-TargetRelease {
    if ($ApkUrl) {
        $version = $ExpectedVersion
        $match = [regex]::Match($ApkUrl, "VK[-_]Music[-_]([0-9]+(?:\.[0-9]+)+)")
        $urlVersion = if ($match.Success) { $match.Groups[1].Value } else { "" }
        if (-not $version) { $version = $urlVersion }
        if (-not $version) { throw "pass -ExpectedVersion when -ApkUrl has no version" }
        if ($urlVersion -and $urlVersion -ne $version) {
            throw "apk_url has version $urlVersion, expected $version"
        }
        $candidates = @([pscustomobject]@{ Name = "apk_url"; Url = $ApkUrl; Size = $null; Signer = $null; VersionCode = $null })
        $mirror = Get-MirrorUrl $version
        if ($mirror -and $mirror -ne $ApkUrl) {
            $candidates += [pscustomobject]@{ Name = "mirror"; Url = $mirror; Size = $null; Signer = $null; VersionCode = $null }
        }
        return [pscustomobject]@{ Version = $version; VersionCode = $null; Candidates = $candidates }
    }

    Write-Log "resolve sources for $(Get-DisplayUrl $SourcePage)"
    $resolved = Invoke-SourceResolver -Version $ExpectedVersion
    $candidates = @()
    foreach ($item in @($resolved.candidates)) {
        if (-not $item.url) { continue }
        $candidates += [pscustomobject]@{
            Name = [string]$item.name
            Url = [string]$item.url
            Size = $item.size
            Signer = $item.signer
            VersionCode = $item.version_code
        }
    }
    if ($candidates.Count -eq 0) { throw "source resolver returned no download candidates" }
    return [pscustomobject]@{
        Version = [string]$resolved.version
        VersionCode = $resolved.version_code
        Candidates = $candidates
    }
}

function Invoke-Download {
    param([object[]]$Candidates, [string]$Path, [string]$Version = "", $VersionCode = $null)
    $part = "$Path.part"
    $expectedSigner = $SignerSha256.ToLowerInvariant()
    $expectedVersionCode = 0
    if ($null -ne $VersionCode) {
        [void][int]::TryParse([string]$VersionCode, [ref]$expectedVersionCode)
    }
    $failures = @()
    foreach ($candidate in $Candidates) {
        $display = Get-DisplayUrl $candidate.Url
        $candidateSigner = if ($candidate.Signer) {
            ([string]$candidate.Signer).Replace(":", "").ToLowerInvariant()
        }
        else {
            ""
        }
        if ($candidateSigner -and $candidateSigner -ne $expectedSigner) {
            $failure = "signer $candidateSigner, expected $expectedSigner"
            Write-Log "skip $display ($($candidate.Name)): $failure" "WARN"
            $failures += "$($candidate.Name) ${display}: $failure"
            continue
        }
        $candidateSize = [int64]0
        if ($null -ne $candidate.Size) {
            [void][int64]::TryParse([string]$candidate.Size, [ref]$candidateSize)
        }
        $failure = "no response"
        for ($attempt = 1; $attempt -le $DownloadRetries; $attempt++) {
            $failure = "no response"
            $retryable = $true
            $ok = $false
            try {
                Write-Log "download $display (attempt $attempt/$DownloadRetries)"
                $response = Invoke-WebRequest -Uri $candidate.Url -OutFile $part -UseBasicParsing -SkipHttpErrorCheck -PassThru -TimeoutSec 900 -Headers @{
                    "User-Agent" = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/131 Safari/537.36"
                }
                $status = [int]$response.StatusCode
                if ($status -lt 200 -or $status -ge 300) {
                    $failure = "HTTP $status"
                }
                elseif (-not (Test-Path -LiteralPath $part) -or (Get-Item -LiteralPath $part).Length -lt 2) {
                    $failure = "empty response"
                }
                else {
                    $length = (Get-Item -LiteralPath $part).Length
                    if ($candidateSize -gt 0 -and $length -ne $candidateSize) {
                        $failure = "size $length, expected $candidateSize"
                    }
                    else {
                        $stream = [IO.File]::OpenRead($part)
                        try {
                            $magic = New-Object byte[] 2
                            $read = $stream.Read($magic, 0, 2)
                        }
                        finally {
                            $stream.Dispose()
                        }
                        if ($read -ne 2 -or $magic[0] -ne 0x50 -or $magic[1] -ne 0x4B) {
                            $failure = "response is not an APK"
                        }
                        else {
                            try {
                                $info = Get-ApkInfo $part
                                if ($info.Package -ne $Package) {
                                    throw "package $($info.Package), expected $Package"
                                }
                                if ($Version -and $info.VersionName -ne $Version) {
                                    throw "version $($info.VersionName), expected $Version"
                                }
                                if ($expectedVersionCode -gt 0 -and $info.VersionCode -ne $expectedVersionCode) {
                                    throw "versionCode $($info.VersionCode), expected $expectedVersionCode"
                                }
                                $signer = Get-ApkSigner $part
                                if ($signer -ne $expectedSigner) {
                                    throw "signer $signer, expected $expectedSigner"
                                }
                                $ok = $true
                            }
                            catch {
                                $failure = "rejected: " + (Get-DownloadError -Exception $_.Exception -Url $candidate.Url)
                                $retryable = $false
                            }
                        }
                    }
                }
                if ($ok) {
                    Move-Item -LiteralPath $part -Destination $Path -Force
                    Write-Log "saved $Path from $display ($($candidate.Name), versionCode $($info.VersionCode), signer $signer)"
                    return
                }
            }
            catch {
                $failure = Get-DownloadError -Exception $_.Exception -Url $candidate.Url
            }
            Remove-Item -LiteralPath $part -Force -ErrorAction SilentlyContinue
            Write-Log "download $display failed: $failure" "WARN"
            if (-not $retryable) { break }
            $retryable = $failure -notmatch '^HTTP 4\d{2}$' -or $failure -match '^HTTP (408|429)$'
            if ($attempt -lt $DownloadRetries -and $retryable) {
                Start-Sleep -Seconds (5 * $attempt)
            }
            elseif (-not $retryable) {
                break
            }
        }
        $failures += "$($candidate.Name) ${display}: $failure"
    }
    $versionText = if ($Version) { " for VK Music $Version" } else { "" }
    throw ("download failed${versionText}: " + ($failures -join "; "))
}

function Test-DeviceConnected {
    $adb = Get-Command adb -ErrorAction SilentlyContinue
    if (-not $adb) { return $false }
    $output = & $adb.Source devices 2>$null
    return [bool]($output -match "(?m)\tdevice\s*$")
}

function Wait-ForDevice {
    if (Test-DeviceConnected) { return $true }
    if ($WaitDeviceSeconds -le 0) { return $false }
    $deadline = (Get-Date).AddSeconds($WaitDeviceSeconds)
    while ((Get-Date) -lt $deadline) {
        Start-Sleep -Seconds 5
        if (Test-DeviceConnected) { return $true }
    }
    return $false
}

function Get-InstalledVersionCode {
    if (-not (Test-DeviceConnected)) { return $null }
    $adb = Get-Command adb -ErrorAction SilentlyContinue
    $dump = & $adb.Source shell dumpsys package $PatchedPackage 2>$null
    $match = [regex]::Match(($dump -join "`n"), "versionCode=(\d+)")
    if ($match.Success) { return [int]$match.Groups[1].Value }
    return $null
}

function Read-KsPassword {
    if (-not (Test-Path -LiteralPath $KsPassFile)) { return "" }
    if (-not $IsWindows) { throw "encrypted password file is supported only on Windows" }
    $encrypted = Get-Content -Raw -LiteralPath $KsPassFile
    $secure = ConvertTo-SecureString $encrypted
    $bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
    try { return [Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr) }
    finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr) }
}

function Read-GitHubToken {
    if (-not (Test-Path -LiteralPath $GitHubTokenFile)) { return "" }
    if (-not $IsWindows) { throw "encrypted token file is supported only on Windows" }
    $encrypted = Get-Content -Raw -LiteralPath $GitHubTokenFile
    $secure = ConvertTo-SecureString $encrypted
    $bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
    try { return [Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr) }
    finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr) }
}

function Invoke-BuildPatch {
    param([string]$ApkPath)
    $script = Join-Path $Root "build_patch.ps1"
    $pwshPath = if ($IsWindows) { Join-Path $PSHOME "pwsh.exe" } else { (Get-Command pwsh).Source }
    $arguments = @(
        "-NoProfile", "-File", $script, "-Apk", $ApkPath, "-Build",
        "-BuildTools", $BuildTools, "-ApkToolJar", $ApkToolJar, "-KeyAlias", $KeyAlias
    )
    if (-not $NoInstall) { $arguments += "-Install" }
    if ($NoLaunch) { $arguments += "-NoLaunch" }
    Write-Log ("run build_patch: " + ($arguments -join " "))
    & $pwshPath @arguments
    if ($LASTEXITCODE -ne 0) { throw "build_patch failed with exit code $LASTEXITCODE" }
}

function Write-ReleaseMetadata {
    param([pscustomobject]$Info, [string]$ApkPath)
    New-Item -ItemType Directory -Path $BuildDir -Force | Out-Null
    $assetName = "VK_Music_$($Info.VersionName)_patched.apk"
    $releaseApk = Join-Path $BuildDir $assetName
    Copy-Item -LiteralPath $ApkPath -Destination $releaseApk -Force
    $hash = (Get-FileHash -LiteralPath $releaseApk -Algorithm SHA256).Hash.ToLowerInvariant()
    $commit = $env:GITHUB_SHA
    if (-not $commit) {
        try { $commit = (& git -C $Root rev-parse HEAD 2>$null | Out-String).Trim() } catch { $commit = "" }
    }
    $metadata = [ordered]@{
        versionName = $Info.VersionName
        versionCode = $Info.VersionCode
        modRevision = [int]$ModRevision
        apk = $assetName
        sha256 = $hash
        size = (Get-Item -LiteralPath $releaseApk).Length
        commit = $commit
    }
    $path = Join-Path $BuildDir "update.json"
    $metadata | ConvertTo-Json | Set-Content -LiteralPath $path -Encoding utf8
    Write-Log "release metadata: $path"
}

function Publish-GitHubRelease {
    if (-not $GitHubToken) { $GitHubToken = Read-GitHubToken }
    if (-not $GitHubToken) { throw "set GITHUB_TOKEN or run -SetGitHubToken" }
    $metaPath = Join-Path $BuildDir "update.json"
    if (-not (Test-Path -LiteralPath $metaPath)) { throw "missing $metaPath" }
    $meta = Get-Content -Raw -LiteralPath $metaPath | ConvertFrom-Json
    $tag = "vk-$($meta.versionName)-$($meta.modRevision)"
    $base = "$GitHubApi/repos/$GitHubRepo/releases"
    $headers = @{
        Authorization = "Bearer $GitHubToken"
        Accept = "application/vnd.github+json"
        "User-Agent" = "vk-music-patcher"
        "X-GitHub-Api-Version" = "2022-11-28"
    }
    $existing = Invoke-WebRequest -Method Get -Uri "$base/tags/$tag" -Headers $headers -SkipHttpErrorCheck
    if ($existing.StatusCode -eq 200) {
        Write-Log "release $tag already exists"
        return
    }
    if ($existing.StatusCode -ne 404) {
        throw "GitHub release lookup failed with HTTP $($existing.StatusCode)"
    }
    $body = [ordered]@{
        tag_name = $tag
        target_commitish = "main"
        name = "VK Music $($meta.versionName) mod $($meta.modRevision)"
        body = "VK Music $($meta.versionName), mod revision $($meta.modRevision), commit $($meta.commit)"
        draft = [bool]$DraftRelease
        prerelease = $false
    } | ConvertTo-Json
    Write-Log "create release $tag"
    $release = Invoke-RestMethod -Method Post -Uri $base -Headers $headers -ContentType "application/json" -Body $body
    $uploadUrl = $release.upload_url
    if (-not $uploadUrl) { throw "release upload_url missing" }
    $assets = @((Join-Path $BuildDir $meta.apk), $metaPath)
    $manifest = Join-Path $BuildDir "patch_manifest.json"
    if (Test-Path -LiteralPath $manifest) { $assets += $manifest }
    foreach ($file in $assets) {
        $name = Split-Path -Leaf $file
        $uri = ($uploadUrl -replace '\{\?[^}]+\}', '') + "?name=$([uri]::EscapeDataString($name))"
        Write-Log "upload $name"
        Invoke-RestMethod -Method Post -Uri $uri -Headers @{
            Authorization = "Bearer $GitHubToken"
            Accept = "application/vnd.github+json"
            "User-Agent" = "vk-music-patcher"
            "X-GitHub-Api-Version" = "2022-11-28"
        } -ContentType "application/octet-stream" -InFile $file | Out-Null
    }
    Write-Log "published $tag"
}

function Install-BuiltApk {
    $adb = Get-Command adb -ErrorAction SilentlyContinue
    if (-not $adb) { throw "adb not found" }
    Write-Log "install $BuiltApk"
    $output = & $adb.Source install -r $BuiltApk 2>&1
    Write-Host ($output -join "`n")
    if ($LASTEXITCODE -ne 0) { throw "adb install failed" }
}

if ($SetPassword) {
    if (-not $IsWindows) { throw "-SetPassword is supported only on Windows" }
    $secure = Read-Host "Keystore password" -AsSecureString
    $secure | ConvertFrom-SecureString | Set-Content -LiteralPath $KsPassFile -NoNewline -Encoding utf8
    Write-Log "password saved to $KsPassFile"
    return
}

if ($SetGitHubToken) {
    if (-not $IsWindows) { throw "-SetGitHubToken is supported only on Windows" }
    $secure = Read-Host "GitHub token" -AsSecureString
    $secure | ConvertFrom-SecureString | Set-Content -LiteralPath $GitHubTokenFile -NoNewline -Encoding utf8
    Write-Log "token saved to $GitHubTokenFile"
    return
}

if ($UnregisterTask) {
    if (-not $IsWindows) { throw "-UnregisterTask is supported only on Windows" }
    Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false -ErrorAction SilentlyContinue
    Write-Log "task removed: $TaskName"
    return
}

if ($RegisterTask) {
    if (-not $IsWindows) { throw "-RegisterTask is supported only on Windows" }
    $at = [datetime]::ParseExact($TaskTime, "HH:mm", $null)
    $pwshPath = Join-Path $PSHOME "pwsh.exe"
    $arguments = "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`" -NoLaunch"
    if ($NoInstall) { $arguments += " -NoInstall" }
    if ($Publish) { $arguments += " -Publish" }
    $action = New-ScheduledTaskAction -Execute $pwshPath -Argument $arguments -WorkingDirectory $Root
    $trigger = New-ScheduledTaskTrigger -Daily -At $at
    $settings = New-ScheduledTaskSettingsSet -StartWhenAvailable -MultipleInstances IgnoreNew `
        -ExecutionTimeLimit (New-TimeSpan -Hours 2)
    Register-ScheduledTask -TaskName $TaskName -Action $action -Trigger $trigger -Settings $settings `
        -Description "VK Music mod auto-update" -Force | Out-Null
    Write-Log "task registered: $TaskName at $TaskTime"
    return
}

if ($ResolveOnly) {
    $resolved = Get-TargetRelease
    Write-Output $resolved.Version
    if ($null -ne $resolved.VersionCode) {
        Write-Output ("versionCode {0}" -f $resolved.VersionCode)
    }
    foreach ($candidate in $resolved.Candidates) {
        Write-Output ("{0} {1}" -f $candidate.Name, (Get-DisplayUrl $candidate.Url))
    }
    return
}

$release = Get-TargetRelease
Write-Log "latest source version: $($release.Version)"

$apkPath = Join-Path $DownloadDir "VK_Music_$($release.Version).apk"
if ((Test-Path -LiteralPath $apkPath) -and -not $Force) {
    Write-Log "cached $apkPath"
}
else {
    if ((Test-Path -LiteralPath $apkPath) -and $Force) {
        Remove-Item -LiteralPath $apkPath -Force
    }
    Invoke-Download -Candidates $release.Candidates -Path $apkPath -Version $release.Version -VersionCode $release.VersionCode
}

$info = Get-ApkInfo $apkPath
if ($info.Package -ne $Package) {
    throw "unexpected package $($info.Package), expected $Package"
}
if ($info.VersionName -ne $release.Version) {
    throw "APK version $($info.VersionName), expected $($release.Version)"
}
if ($null -ne $release.VersionCode -and $info.VersionCode -ne [int]$release.VersionCode) {
    throw "APK versionCode $($info.VersionCode), expected $($release.VersionCode)"
}
$signer = Get-ApkSigner $apkPath
if ($signer -ne $SignerSha256.ToLowerInvariant()) {
    throw "unexpected signer $signer"
}
Write-Log "verified $Package $($info.VersionName) versionCode $($info.VersionCode)"

$installedCode = Get-InstalledVersionCode
if ($null -ne $installedCode -and $installedCode -ge $info.VersionCode -and -not $Force) {
    Write-Log "up to date: installed versionCode $installedCode"
    return
}
if ($CheckOnly) {
    if ($null -eq $installedCode) {
        Write-Log "target ready: $($info.VersionName) versionCode $($info.VersionCode), installed version unknown"
    }
    else {
        Write-Log "update available: $($info.VersionName) versionCode $($info.VersionCode)"
    }
    return
}
if (-not $NoInstall) {
    if (-not (Wait-ForDevice)) { throw "no adb device connected" }
    if ($null -ne $installedCode) {
        Write-Log "installed versionCode $installedCode, target $($info.VersionCode)"
    }
    else {
        Write-Log "patched package is not installed, target $($info.VersionCode)"
    }
}

if ($NoBuild) {
    if (-not (Test-Path -LiteralPath $BuiltApk)) { throw "missing built APK: $BuiltApk" }
    $built = Get-ApkInfo $BuiltApk
    if ($built.VersionCode -lt $info.VersionCode) {
        throw "built APK versionCode $($built.VersionCode) is older than $($info.VersionCode)"
    }
    Write-Log "using existing $BuiltApk"
    Write-ReleaseMetadata -Info $built -ApkPath $BuiltApk
    if ($Publish) { Publish-GitHubRelease }
    if (-not $NoInstall) { Install-BuiltApk }
    return
}

if (-not $KsPass) { $KsPass = Read-KsPassword }
if (-not $KsPass) { throw "set VKM_KS_PASS or run -SetPassword" }
$env:VKM_KS_PASS = $KsPass
$env:VKM_MOD_REVISION = $ModRevision

Invoke-BuildPatch -ApkPath $apkPath
Write-ReleaseMetadata -Info $info -ApkPath $BuiltApk
if ($Publish) { Publish-GitHubRelease }
Write-Log "update finished: $($info.VersionName) versionCode $($info.VersionCode) modRevision $ModRevision"
