# Installs Android platform-tools and the Android Emulator for the current user.
# Requires the SDK command-line tools and JDK from install-android-sdk.ps1.
# By running this script you agree to Google's Android SDK License Agreement.

$ErrorActionPreference = 'Continue'
$androidHome = Join-Path $env:LOCALAPPDATA 'Android'
$sdk = Join-Path $androidHome 'Sdk'
$jdk = Join-Path $androidHome 'jdk-17'
$env:JAVA_HOME = $jdk
$env:ANDROID_HOME = $sdk
$env:ANDROID_SDK_ROOT = $sdk
$env:Path = (Join-Path $jdk 'bin') + ';' + (Join-Path $sdk 'cmdline-tools\latest\bin') + ';' + $env:Path

$sdkmanager = Join-Path $sdk 'cmdline-tools\latest\bin\sdkmanager.bat'
if (-not (Test-Path $sdkmanager)) { throw "sdkmanager not found. Run install-android-sdk.ps1 first: $sdkmanager" }
if (-not (Test-Path (Join-Path $jdk 'bin\java.exe'))) { throw "JDK not found. Run install-android-sdk.ps1 first: $jdk" }

Write-Host 'Accepting Android SDK licenses (read them first at https://developer.android.com/studio/terms)...'
1..200 | ForEach-Object { 'y' } | & $sdkmanager --sdk_root=$sdk --licenses | Out-Null

Write-Host 'Installing platform-tools and the Android Emulator...'
& $sdkmanager --sdk_root=$sdk 'platform-tools' 'emulator'
if ($LASTEXITCODE -ne 0) { throw "sdkmanager install failed with exit code $LASTEXITCODE" }

$checks = @(
    (Join-Path $sdk 'platform-tools\adb.exe'),
    (Join-Path $sdk 'emulator\emulator.exe')
)
foreach ($check in $checks) {
    if (-not (Test-Path $check)) { throw "Expected file missing after install: $check" }
}
Write-Host 'Step 2 complete: platform-tools and emulator are installed.'
