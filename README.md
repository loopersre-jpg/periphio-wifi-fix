# Periphio WiFi 5G + BT 4.2 USB Adapter — Windows 11 Insider Fix

Fixes "Unknown USB Device (Device Descriptor Request Failed)" error on Windows 11 Insider builds (24H2+/26300+) for Periphio adapters using the **Realtek RTL8822BU** chipset.

## The Problem

On Windows 11 Insider builds 26300+, the **WiFi function** (MI_02) of the RTL8822BU composite USB device fails to enumerate. The Bluetooth part still works, but the WiFi adapter never appears in Device Manager nor notification bar.

## The Fix

1. **Unplug** the adapter
2. **Run** `periphio_fix.ps1` **as Administrator** (Right-click → Run with PowerShell)
3. **Restart** your PC
4. **Plug** the adapter into a back USB port

The script:
- Cleans up phantom/stale device entries
- Installs the correct Realtek driver (`netrtwlanu.inf` v1030.52.731.2025)
- Applies `ForcedUsbMode` registry fix
- Disables USB selective suspend
- Rescans for hardware changes

## Files

- `periphio_fix.ps1` — The fix script (run as Admin)
- `netrtwlanu.inf` — Realtek RTL8822BU WiFi driver
- `rtwlanu.sys` — Driver sys file
- Other `.dll`/`.cat` files — Supporting driver components

## Chipset

| Component | Detail |
|-----------|--------|
| WiFi Chip | Realtek RTL8822BU |
| WiFi HWID | `USB\VID_0BDA&PID_B82C&MI_02` |
| Bluetooth | Realtek Bluetooth 4.2 (appears as 4.0) |
| BT HWID | `USB\VID_0BDA&PID_B82C` |

## Tested On

- Windows 11 Insider Preview build 26300.8289 (Dev Channel)
- Periphio 5G WiFi + Bluetooth 4.2 USB adapter