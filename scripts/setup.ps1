# Runs the complete setup. Requires Windows 10/11 and internet access to Google/Microsoft.
# By running this script you agree to Google's Android SDK License Agreement:
# https://developer.android.com/studio/terms

$ErrorActionPreference = 'Stop'
$steps = @(
    'install-android-sdk.ps1',
    'install-android-packages.ps1',
    'install-system-image.ps1',
    'create-avd.ps1'
)

foreach ($step in $steps) {
    Write-Host ''
    Write-Host "=== $step ==="
    try {
        & (Join-Path $PSScriptRoot $step)
    } catch {
        Write-Host "Setup stopped at ${step}: $($_.Exception.Message)" -ForegroundColor Red
        throw
    }
}

Write-Host ''
Write-Host 'Setup complete.'
Write-Host '1. Make sure virtualization and Windows Hypervisor Platform are enabled.'
Write-Host '2. Start the emulator:'
Write-Host ('   "' + (Join-Path $env:LOCALAPPDATA 'Android\Sdk\emulator\emulator.exe') + '" -avd Pixel8_Android16_Play')
Write-Host '3. For proxy and Google sign-in help, see README.md.'
