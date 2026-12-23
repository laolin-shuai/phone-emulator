# Creates and tunes a Pixel AVD backed by the Google Play system image.

param(
    [int]$ApiLevel = 36,
    [string]$AvdName = 'Pixel8_Android16_Play',
    [int]$RamMB = 6144,
    [int]$Cores = 4
)

$ErrorActionPreference = 'Continue'
$androidHome = Join-Path $env:LOCALAPPDATA 'Android'
$sdk = Join-Path $androidHome 'Sdk'
$jdk = Join-Path $androidHome 'jdk-17'
$env:JAVA_HOME = $jdk
$env:ANDROID_HOME = $sdk
$env:ANDROID_SDK_ROOT = $sdk
$env:Path = (Join-Path $jdk 'bin') + ';' + (Join-Path $sdk 'cmdline-tools\latest\bin') + ';' + $env:Path

$avdmanager = Join-Path $sdk 'cmdline-tools\latest\bin\avdmanager.bat'
$image = "system-images;android-$ApiLevel;google_apis_playstore;x86_64"
$imageDir = Join-Path $sdk ("system-images\android-$ApiLevel\google_apis_playstore\x86_64")
if (-not (Test-Path (Join-Path $imageDir 'system.img'))) {
    throw "System image not installed: $imageDir. Run install-system-image.ps1 first."
}

$devList = (& $avdmanager list device 2>&1 | Out-String)
if ($LASTEXITCODE -ne 0) { throw "avdmanager list device failed with exit code $LASTEXITCODE" }
$ids = [regex]::Matches($devList, 'id: \d+ or "([^"]+)"') | ForEach-Object { $_.Groups[1].Value }

$device = $null
foreach ($candidate in 'pixel_8', 'pixel_7', 'pixel_6', 'pixel_5', 'pixel_4', 'pixel', 'pixel_3a') {
    if ($ids -contains $candidate) { $device = $candidate; break }
}
if (-not $device) { $device = $ids | Where-Object { $_ -match '^pixel' } | Select-Object -First 1 }
if (-not $device) { throw 'No Pixel device profile found.' }
Write-Host "Creating AVD '$AvdName' with device '$device' and image '$image'..."

'no' | & $avdmanager create avd -n $AvdName -k $image -d $device --force *>&1 | ForEach-Object { Write-Host $_ }
if ($LASTEXITCODE -ne 0) { throw "avdmanager create failed with exit code $LASTEXITCODE" }

$avdDir = Join-Path (Join-Path $env:USERPROFILE '.android\avd') "$AvdName.avd"
$config = Join-Path $avdDir 'config.ini'
if (-not (Test-Path $config)) { throw "AVD config missing: $config" }

$settings = [ordered]@{
    'PlayStore.enabled'         = 'true'
    'hw.ramSize'                = [string]$RamMB
    'hw.cpu.ncore'              = [string]$Cores
    'disk.dataPartition.size'   = '16G'
    'hw.gpu.enabled'            = 'yes'
    'hw.gpu.mode'               = 'auto'
    'hw.keyboard'               = 'yes'
    'hw.audioInput'             = 'yes'
    'hw.audioOutput'            = 'yes'
    'fastboot.forceColdBoot'    = 'no'
    'fastboot.forceFastBoot'    = 'yes'
    'showDeviceFrame'           = 'no'
}
$lines = [System.Collections.Generic.List[string]](Get-Content $config)
foreach ($key in $settings.Keys) {
    $value = $settings[$key]
    $found = $false
    for ($i = 0; $i -lt $lines.Count; $i++) {
        if ($lines[$i] -match ('^' + [regex]::Escape($key) + '=')) {
            $lines[$i] = "$key=$value"
            $found = $true
            break
        }
    }
    if (-not $found) { $lines.Add("$key=$value") }
}
[System.IO.File]::WriteAllLines($config, $lines, [System.Text.Encoding]::UTF8)

Write-Host '--- config.ini highlights ---'
Get-Content $config | Select-String -Pattern '^(PlayStore\.enabled|hw\.ramSize|hw\.cpu\.ncore|disk\.dataPartition\.size|hw\.gpu\.|image\.sysdir|hw\.device\.name)' | ForEach-Object { Write-Host $_.Line }
Write-Host "Step 4 complete. AVD: $AvdName"
Write-Host "Start: `"$sdk\emulator\emulator.exe`" -avd $AvdName"
