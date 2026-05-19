# Periphio WiFi + BT 4.2 USB Adapter Driver Installer (v1030.52.1216.2025)
# Run as Administrator

Write-Host "=== Periphio WiFi 5G + BT 4.2 USB Adapter Fix ===" -ForegroundColor Cyan
Write-Host "Realtek RTL8822BU Driver v1030.52.1216.2025 (Jan 2026)" -ForegroundColor Cyan
Write-Host ""

# Check admin
if (-NOT ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Host "[!] This script must be run as Administrator!" -ForegroundColor Red
    pause
    exit 1
}

# Step 1: Clean phantom devices
Write-Host "[1/6] Cleaning phantom/failed network devices..." -ForegroundColor Yellow
$phantom = Get-CimInstance Win32_PnPEntity | Where-Object { $_.Status -eq 'Error' -and $_.ClassGuid -eq '{4d36e972-e325-11ce-bfc1-08002be10318}' }
if ($phantom) {
    foreach ($dev in $phantom) {
        Write-Host "  Removing phantom: $($dev.Name) ($($dev.DeviceID))" -ForegroundColor Gray
        $null = pnputil -remove-device $dev.DeviceID 2>&1
    }
} else { Write-Host "  No phantom devices found." -ForegroundColor Green }

# Step 2: Install the driver
$infPath = "$PSScriptRoot\netrtwlanu.inf"
if (Test-Path $infPath) {
    Write-Host "[2/6] Installing Realtek RTL8822BU driver..." -ForegroundColor Yellow
    $result = pnputil -a $infPath 2>&1
    Write-Host $result -ForegroundColor Gray
} else {
    Write-Host "[!] netrtwlanu.inf not found in script directory." -ForegroundColor Red
    pause
    exit 1
}

# Step 3: Apply ForcedUsbMode registry fix
Write-Host "[3/6] Applying ForcedUsbMode registry fix..." -ForegroundColor Yellow
$netGUID = "{4d36e972-e325-11ce-bfc1-08002be10318}"
$adapters = Get-ChildItem "HKLM:\SYSTEM\CurrentControlSet\Control\Class\$netGUID"
foreach ($ad in $adapters) {
    $name = $ad.GetValue("DriverDesc")
    if ($name -like "*Realtek*8822*" -or $name -like "*Realtek*8821*") {
        Write-Host "  Found adapter: $name ($($ad.PSChildName))" -ForegroundColor Gray
        Set-ItemProperty -Path $ad.PSPath -Name "ForcedUsbMode" -Value 1 -Type DWord -Force
        Write-Host "  ForcedUsbMode set to 1" -ForegroundColor Green
    }
}

# Step 4: Disable USB selective suspend
Write-Host "[4/6] Disabling USB selective suspend..." -ForegroundColor Yellow
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Power" -Name "HibernateEnabled" -Value 1 -Type DWord -Force
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\2a737441-1930-4402-8d77-b2bebba308a3\48e6b7a6-50f5-4782-a5d4-53bb8f07e226" -Name "Attributes" -Value 2 -Type DWord -Force

# Step 5: Restart network adapters
Write-Host "[5/6] Restarting WiFi adapter..." -ForegroundColor Yellow
Restart-NetAdapter -Name "*Realtek*8822*" -ErrorAction SilentlyContinue
Restart-NetAdapter -Name "*Realtek*" -ErrorAction SilentlyContinue

# Step 6: Scan for hardware changes
Write-Host "[6/6] Scanning for hardware changes..." -ForegroundColor Yellow
$null = pnputil -scan-devices 2>&1

Write-Host ""
Write-Host "=== Done ===" -ForegroundColor Cyan
Write-Host "If WiFi is still not working, restart your PC and run this script again." -ForegroundColor White
pause
