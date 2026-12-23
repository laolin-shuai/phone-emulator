# Installs the Android SDK command-line tools and a portable JDK 17 for the current user.
# No administrator rights are required for this step.
# By running this script you agree to Google's Android SDK License Agreement:
# https://developer.android.com/studio/terms

$ErrorActionPreference = 'Continue'
$ProgressPreference = 'SilentlyContinue'

$androidHome = Join-Path $env:LOCALAPPDATA 'Android'
$sdk = Join-Path $androidHome 'Sdk'
$jdk = Join-Path $androidHome 'jdk-17'
$tmp = Join-Path $env:TEMP 'android-setup'
New-Item -ItemType Directory -Force -Path $androidHome, $tmp | Out-Null

if (-not (Get-Command curl.exe -ErrorAction SilentlyContinue)) {
    throw 'curl.exe was not found. Windows 10 1803+ or Windows 11 is required.'
}

function Get-RemoteFile {
    param(
        [string]$Url,
        [string]$OutFile,
        [switch]$Quiet
    )
    if ((Test-Path $OutFile) -and ((Get-Item $OutFile).Length -gt 0)) {
        Write-Host "Using cached $OutFile"
        return
    }
    Write-Host "Downloading $Url"
    $curlArgs = @('-L', '--fail', '--retry', '3', '--connect-timeout', '30', '-o', $OutFile, $Url)
    if ($Quiet) { $curlArgs = @('-sS') + $curlArgs }
    & curl.exe @curlArgs
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path $OutFile) -or (Get-Item $OutFile).Length -eq 0) {
        throw "Download failed: $Url"
    }
}

# 1. Resolve the newest command-line tools package from Google's repository index.
$repoXml = Join-Path $tmp 'repository2-3.xml'
Remove-Item $repoXml -Force -ErrorAction SilentlyContinue
Get-RemoteFile -Url 'https://dl.google.com/android/repository/repository2-3.xml' -OutFile $repoXml -Quiet
$content = Get-Content -Raw $repoXml
$match = [regex]::Matches($content, 'commandlinetools-win-(\d+)_latest\.zip') |
    ForEach-Object { [pscustomobject]@{ Number = [int]$_.Groups[1].Value; Name = $_.Value } } |
    Sort-Object Number -Descending | Select-Object -First 1
if (-not $match) { throw 'Could not find the command-line tools package in the SDK index.' }
$cmdZip = Join-Path $tmp $match.Name
Get-RemoteFile -Url ("https://dl.google.com/android/repository/" + $match.Name) -OutFile $cmdZip
Write-Host "Command-line tools package: $($match.Name)"

$cmdExtract = Join-Path $tmp 'cmdline-extract'
if (Test-Path $cmdExtract) { Remove-Item -Recurse -Force $cmdExtract }
Expand-Archive -Path $cmdZip -DestinationPath $cmdExtract -Force
$latest = Join-Path $sdk 'cmdline-tools\latest'
New-Item -ItemType Directory -Force -Path (Split-Path $latest -Parent) | Out-Null
if (Test-Path $latest) { Remove-Item -Recurse -Force $latest }
Move-Item (Join-Path $cmdExtract 'cmdline-tools') $latest

# 2. Portable JDK 17. Microsoft OpenJDK is preferred; Temurin is the fallback.
$jdkZip = Join-Path $tmp 'jdk17.zip'
$jdkUrls = @(
    'https://aka.ms/download-jdk/microsoft-jdk-17-windows-x64.zip',
    'https://api.adoptium.net/v3/binary/latest/17/ga/windows/x64/jdk/hotspot/normal/eclipse'
)
$jdkDownloaded = $false
if ((Test-Path $jdkZip) -and ((Get-Item $jdkZip).Length -gt 0)) {
    $jdkDownloaded = $true
    Write-Host "Using cached $jdkZip"
}
if (-not $jdkDownloaded) {
    foreach ($url in $jdkUrls) {
        Remove-Item $jdkZip -Force -ErrorAction SilentlyContinue
        try {
            Get-RemoteFile -Url $url -OutFile $jdkZip
            $jdkDownloaded = $true
            break
        } catch {
            Write-Warning $_.Exception.Message
        }
    }
}
if (-not $jdkDownloaded) { throw 'JDK download failed.' }

$jdkExtract = Join-Path $tmp 'jdk-extract'
if (Test-Path $jdkExtract) { Remove-Item -Recurse -Force $jdkExtract }
Expand-Archive -Path $jdkZip -DestinationPath $jdkExtract -Force
$javaExe = Get-ChildItem -Path $jdkExtract -Filter java.exe -Recurse |
    Where-Object FullName -match '\\bin\\java\.exe$' | Select-Object -First 1
if (-not $javaExe) { throw 'java.exe not found in the downloaded JDK.' }
$jdkSource = Split-Path (Split-Path $javaExe.FullName -Parent) -Parent
if (Test-Path $jdk) { Remove-Item -Recurse -Force $jdk }
Move-Item $jdkSource $jdk

$env:JAVA_HOME = $jdk
$env:Path = (Join-Path $jdk 'bin') + ';' + (Join-Path $latest 'bin') + ';' + $env:Path

if (-not (Test-Path (Join-Path $jdk 'bin\java.exe'))) { throw 'java.exe was not installed.' }
if (-not (Test-Path (Join-Path $latest 'bin\sdkmanager.bat'))) { throw 'sdkmanager.bat was not installed.' }
Write-Host "SDK: $sdk"
Write-Host "JDK: $jdk"
Write-Host 'Step 1 complete: SDK command-line tools and JDK are installed.'
