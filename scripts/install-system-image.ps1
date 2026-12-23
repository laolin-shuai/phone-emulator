# Downloads and installs a Google Play system image from Google's official repository.
# The archive is verified against the SHA-1 published in the sys-img index before extraction.

param(
    [int]$ApiLevel = 36,
    [string]$Tag = 'google_apis_playstore',
    [string]$Abi = 'x86_64'
)

$ErrorActionPreference = 'Continue'
$androidHome = Join-Path $env:LOCALAPPDATA 'Android'
$sdk = Join-Path $androidHome 'Sdk'
$packageId = "system-images;android-$ApiLevel;$Tag;$Abi"
$indexUrl = "https://dl.google.com/android/repository/sys-img/$Tag/sys-img2-3.xml"
$indexFile = Join-Path $env:TEMP ("android-sysimg-$Tag.xml")
New-Item -ItemType Directory -Force -Path $androidHome | Out-Null

if (-not (Get-Command curl.exe -ErrorAction SilentlyContinue)) {
    throw 'curl.exe was not found. Windows 10 1803+ or Windows 11 is required.'
}

Write-Host "Reading package metadata from $indexUrl"
& curl.exe -sS -L --fail --retry 5 --connect-timeout 30 -o $indexFile $indexUrl
if ($LASTEXITCODE -ne 0) { throw "Could not download the sys-img index: $indexUrl" }

[xml]$index = Get-Content -Raw -Encoding UTF8 $indexFile
$pkg = $index.SelectNodes("//*[local-name()='remotePackage' and @path='$packageId']") | Select-Object -First 1
if (-not $pkg) { throw "Package not found in the index: $packageId" }
$complete = $pkg.SelectNodes(".//*[local-name()='complete']") | Select-Object -First 1
if (-not $complete) { throw "No complete archive found for package: $packageId" }
$fileNameNode = $complete.SelectSingleNode("*[local-name()='url']")
$sizeNode = $complete.SelectSingleNode("*[local-name()='size']")
$checksumNode = $complete.SelectSingleNode("*[local-name()='checksum']")
if (-not $fileNameNode -or -not $sizeNode -or -not $checksumNode) {
    throw "Incomplete archive metadata for package: $packageId"
}
$fileName = $fileNameNode.InnerText.Trim()
$expectedSize = [long]$sizeNode.InnerText.Trim()
$expectedSha1 = $checksumNode.InnerText.Trim().ToLowerInvariant()
$downloadUrl = "https://dl.google.com/android/repository/sys-img/$Tag/$fileName"

$cacheDir = Join-Path $androidHome 'cache'
New-Item -ItemType Directory -Force -Path $cacheDir | Out-Null
$zip = Join-Path $cacheDir $fileName

$needsDownload = $true
if (Test-Path $zip) {
    $zipItem = Get-Item $zip
    if ($zipItem.Length -eq $expectedSize) {
        $cachedHash = (Get-FileHash -Path $zip -Algorithm SHA1).Hash.ToLowerInvariant()
        if ($cachedHash -eq $expectedSha1) {
            Write-Host "Using verified cached archive: $zip"
            $needsDownload = $false
        } else {
            Write-Warning 'Cached archive checksum mismatch; removing it.'
            Remove-Item $zip -Force
        }
    } elseif ($zipItem.Length -gt $expectedSize) {
        Remove-Item $zip -Force
    }
}
if ($needsDownload) {
    Write-Host "Downloading $downloadUrl"
    & curl.exe -L --fail --retry 5 --retry-delay 5 -C - --progress-bar -o $zip $downloadUrl
    if ($LASTEXITCODE -ne 0) { throw "Download failed: $downloadUrl" }
    $item = Get-Item $zip -ErrorAction SilentlyContinue
    if (-not $item -or $item.Length -ne $expectedSize) {
        throw "Downloaded size mismatch. Expected $expectedSize bytes."
    }
    $sha1 = (Get-FileHash -Path $zip -Algorithm SHA1).Hash.ToLowerInvariant()
    if ($sha1 -ne $expectedSha1) {
        Remove-Item $zip -Force -ErrorAction SilentlyContinue
        throw 'Downloaded archive failed SHA-1 verification.'
    }
    Write-Host 'SHA-1 verified.'
}

$destParent = Join-Path $sdk "system-images\android-$ApiLevel\$Tag"
$imageDir = Join-Path $destParent $Abi
New-Item -ItemType Directory -Force -Path $destParent | Out-Null

Write-Host "Extracting to $destParent"
$tar = Join-Path $env:SystemRoot 'System32\tar.exe'
if (Test-Path $tar) {
    & $tar -xf $zip -C $destParent
    if ($LASTEXITCODE -ne 0) { throw "tar extraction failed with exit code $LASTEXITCODE" }
} else {
    Expand-Archive -Path $zip -DestinationPath $destParent -Force
}

$required = @('system.img', 'vendor.img', 'source.properties')
foreach ($name in $required) {
    if (-not (Test-Path (Join-Path $imageDir $name))) { throw "Expected image file missing: $name" }
}
Write-Host "Step 3 complete: system image installed at $imageDir"
