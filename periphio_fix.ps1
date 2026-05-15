# Periphio RTL8822BU WiFi Fix — Run as Administrator
Write-Host "=== Periphio WiFi Fix ===" -ForegroundColor Cyan

# Install the included driver
$scriptPath = Split-Path -Parent $MyInvocation.MyCommand.Path
$infPath = Join-Path $scriptPath "netrtwlanu.inf"
if (Test-Path $infPath) {
    Write-Host "[1/4] Installing Realtek RTL8822BU driver..." -ForegroundColor Yellow
    pnputil /add-driver $infPath /install
} else {
    Write-Host "[1/4] No driver INF found, using Windows inbox driver..." -ForegroundColor Yellow
}

# Clean phantom devices
Write-Host "[2/4] Cleaning phantom devices..." -ForegroundColor Yellow
Get-PnpDevice | Where-Object { $_.Problem -eq 2 -and $_.InstanceId -match 'B82C|VID_0000' } | ForEach-Object {
    pnputil /remove-device $_.InstanceId /force 2>$null
}

# Apply ForcedUsbMode
Write-Host "[3/4] Applying registry fixes..." -ForegroundColor Yellow
$netClassGuid = "{4d36e972-e325-11ce-bfc1-08002be10318}"
$idx = 0
while ($idx -le 20) {
    $key = "HKLM:\SYSTEM\CurrentControlSet\Control\Class\$netClassGuid\$('{0:D4}' -f $idx)"
    if (Test-Path $key) {
        try {
            $val = (Get-ItemProperty -Path $key -Name DriverDesc -ErrorAction SilentlyContinue).DriverDesc
            if ($val -match '802.11|Realtek|8822|8821|RTL') {
                Set-ItemProperty -Path $key -Name ForcedUsbMode -Value 1 -Type DWord -ErrorAction SilentlyContinue
                Write-Host "  ForcedUsbMode=1 applied" -ForegroundColor Green
            }
        } catch {}
    }
    $idx++
}
reg add "HKLM\SYSTEM\CurrentControlSet\Services\USB" /v DisableSelectiveSuspend /t REG_DWORD /d 1 /f 2>$null

# Rescan
Write-Host "[4/4] Scanning for hardware changes..." -ForegroundColor Yellow
pnputil /scan-devices

Write-Host "" -ForegroundColor Cyan
Write-Host "=== DONE ===" -ForegroundColor Cyan
Write-Host "1. UNPLUG the adapter" -ForegroundColor White
Write-Host "2. RESTART your PC" -ForegroundColor White
Write-Host "3. PLUG into a BACK USB port" -ForegroundColor White
Write-Host "" -ForegroundColor Cyan
pause
