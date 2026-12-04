# Runbook: Desktop Hardware, BIOS/UEFI & POST Troubleshooting

**Audience:** IT support staff | **Applies to:** Windows/Linux desktops & laptops

---

## 1. Triage – Ask First
1. What exactly happens? (no power / fans spin but no display / beeps / error text / boots then crashes)
2. When did it start? Anything changed? (new RAM, update, drop, spill, moved desk)
3. Any lights, beeps, or on-screen codes? Count beeps, photograph screens.

## 2. POST (Power-On Self-Test) – Symptom Map
POST runs before the OS: checks CPU, RAM, GPU, storage. **Beep/LED codes vary by vendor
(AMI, Award/Phoenix, Insyde, Dell, HP, Lenovo) – always confirm in the model's service manual.**

| Symptom | Common Cause | First Steps |
|---|---|---|
| No power at all | PSU, outlet, power cable, front-panel switch | Try known-good outlet/cable; laptop: remove AC + battery, hold power 30s, retry |
| Fans spin, no display | RAM seating, GPU, monitor/cable | Check monitor input/cable; reseat RAM; test one stick at a time; move cable to onboard video |
| Repeating beeps | Commonly RAM (vendor-specific) | Reseat/swap RAM; check service manual for exact code |
| Boots, "No bootable device" | Boot order, failed drive, wrong UEFI/Legacy mode | Check BIOS boot order + drive detected; verify UEFI mode matches install |
| "CMOS checksum error" / wrong date | Dead CMOS battery | Replace CR2032; re-enter BIOS settings |
| BitLocker recovery screen | BIOS/Secure Boot/TPM change or firmware update | Get recovery key (user's Microsoft/ASU account or IT); revert recent BIOS change |
| Random restarts / shutdowns | Overheating, PSU, RAM | Check temps, clean dust, run memory test |

## 3. BIOS/UEFI – Common Tasks
| Task | Where (varies by vendor) | Notes |
|---|---|---|
| Enter BIOS | F2 / Del / F10 / F12 at logo; or Windows: Settings → System → Recovery → Advanced startup → UEFI Firmware Settings | Acer/Insyde: F2 |
| Boot order / one-time boot menu | Boot tab / F12 | Use one-time menu for USB installs |
| UEFI vs Legacy (CSM) | Boot tab | Windows 11 needs UEFI + Secure Boot + TPM 2.0 |
| Secure Boot | Boot/Security tab | Changing it can trigger BitLocker recovery – suspend BitLocker first |
| Virtualization (VT-x / AMD-V) | Advanced / CPU config | Required for Hyper-V, WSL2, Docker, VMware |
| TPM | Security tab | Required for Windows 11 + BitLocker |
| Supervisor password | Security tab | Department machines: set per policy, store in vault |
| Firmware update | Vendor tool (Dell Command, HP Support Assistant, Lenovo Vantage, Acer site) | **Suspend BitLocker first**, keep on AC power |

**Rule:** document the original setting before changing anything; exit with "Discard Changes" if only inspecting.

## 4. Hardware Diagnostics
| Check | Windows | Linux |
|---|---|---|
| System / BIOS info | `msinfo32`, `Get-CimInstance Win32_BIOS` | `sudo dmidecode -t bios` |
| RAM test | Windows Memory Diagnostic (`mdsched.exe`) | `memtest86+` (boot from USB) |
| Disk health | `wmic diskdrive get status`, vendor tool, CrystalDiskInfo | `sudo smartctl -a /dev/sda` |
| Hardware list | Device Manager (yellow ! = driver issue) | `lshw -short`, `lsblk`, `lspci` |
| Logs | Event Viewer → System (Kernel-Power 41 = unexpected shutdown) | `journalctl -b -p err`, `dmesg` |
| Vendor diagnostics | Dell ePSA (F12), HP F2, Lenovo F10 | same – boot-time diagnostics |

## 5. Common Swaps (power off, unplug, ground yourself)
- **RAM:** match type (DDR4/DDR5), speed; laptops = SO-DIMM; seat until clips lock
- **SSD:** check form factor (2.5" SATA vs M.2 SATA vs M.2 NVMe); clone or reinstall OS; update boot order
- **Monitor/peripherals:** test known-good cable/port first; check display input source
- **Moving equipment:** use carts for heavy items; lift with legs (role requires up to 40 lbs)

## 6. Verified on My Machine (Acer Predator PHN16S-71)
- BIOS: **INSYDE Corp. V1.26** (via `Get-CimInstance Win32_BIOS` in `08-macos-windows-admin/win_admin.ps1`)
- Boot mode **UEFI**, Secure Boot state checked in `msinfo32`
- **Intel VT-x enabled** in BIOS → required for WSL2, Docker, and VMware used in this homelab
