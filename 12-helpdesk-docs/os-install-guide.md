# OS Installation & Configuration Guide

**My hands-on experience:** dual-booted **Ubuntu** and **Kali Linux** alongside Windows (disk partitioning, UEFI boot order, GRUB bootloader); this homelab runs Ubuntu 26.04 on WSL2.

## Before any install
- Back up user data; confirm license/activation for Windows
- Check firmware: **UEFI** mode, Secure Boot, TPM 2.0 (Windows 11), VT-x if VMs/WSL needed
- **Suspend BitLocker** before changing BIOS settings or partitions
- Create installer USB: Rufus/Media Creation Tool (Windows), `dd` or balenaEtcher (Linux), `createinstallmedia` (macOS)

## Ubuntu
1. Boot from USB (F12 one-time boot menu) → **Install Ubuntu**
2. Dual boot: "Install alongside Windows" or manual partitioning (EFI partition shared, `/` ext4, optional swap)
3. After install: `sudo apt update && sudo apt full-upgrade`, enable `ufw`, create non-root admin user, install `openssh-server` if remote access needed
4. Verify: `lsb_release -a`, `lsblk`, `efibootmgr` (boot entries)

## Windows 11
1. Boot from Media Creation Tool USB → Custom install → select/clean target partition
2. Requirements: UEFI + Secure Boot + TPM 2.0
3. After install: Windows Update, drivers (vendor support site), Defender on, BitLocker recovery key backed up
4. Department machines: join domain/Intune per IT policy, install standard software

## macOS
1. **Reinstall:** boot into **Recovery** (Apple silicon: hold power button → Options; Intel: `Cmd + R`) → Reinstall macOS
2. **Clean install:** Recovery → Disk Utility → erase (APFS) → Reinstall macOS
3. **Bootable USB:** `sudo /Applications/Install\ macOS\ <Name>.app/Contents/Resources/createinstallmedia --volume /Volumes/USB`
4. After install: Software Update, FileVault on, firewall on, managed via MDM (e.g. Jamf/Intune) in university environments
5. Check security state: `fdesetup status`, `spctl --status`, `csrutil status` (see `08-macos-windows-admin/mac_admin.sh`)

## Common install problems
| Problem | Fix |
|---|---|
| USB not in boot menu | Recreate USB in GPT/UEFI mode; disable CSM/Legacy mismatch |
| Windows "This PC can't run Windows 11" | Enable TPM (PTT/fTPM) and Secure Boot in BIOS |
| Dual boot boots straight to Windows | Fix UEFI boot order / `efibootmgr`; disable Windows Fast Startup |
| BitLocker recovery prompt after BIOS change | Enter recovery key; suspend BitLocker before future changes |
