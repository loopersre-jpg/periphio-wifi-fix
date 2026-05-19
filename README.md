# Periphio WiFi 5G + BT 4.2 USB Adapter — Realtek RTL8822BU Driver

Fixes missing/broken WiFi on **Windows 11 Insider Preview build 26300** after the USB/xHCI stack fails to enumerate the MI_02 interface of the RTL8822BU chipset.

## Specs

| Component | Detail |
|-----------|--------|
| Adapter | Periphio WiFi 5G + BT 4.2 USB Adapter |
| Chipset | Realtek RTL8822BU |
| WiFi HWID | `USB\VID_0BDA&PID_B82C&MI_02` |
| BT HWID | `USB\VID_0BDA&PID_B82C` |
| Driver | v1030.52.1216.2025 (Jan 9, 2026) |
| Windows | 10/11 x64 |

## Fix

1. **Run** `periphio_fix.ps1` **as Administrator**
2. The script installs the bundled driver via `pnputil`, applies the `ForcedUsbMode=1` registry fix, and disables USB selective suspend
3. **Restart** your PC

## Contents

| File | Purpose |
|------|---------|
| `netrtwlanu.inf` | Realtek 8822BU WiFi driver configuration |
| `rtwlanu.sys` | Driver binary |
| `netrtwlanu.cat` | Security catalog |
| `*.dll`, `*.exe` | Driver support libraries/services |
| `periphio_fix.ps1` | Silent installer & fix script |

## Root Cause

Windows 11 Insider build 26300 has a USB/xHCI stack regression that prevents the second function (MI_02) of composite USB devices from enumerating properly. The `ForcedUsbMode=1` registry key forces the driver to use USB mode directly, bypassing the broken enumeration path.

---

<span style="color: #2196F3;">Made by big pickle</span>
