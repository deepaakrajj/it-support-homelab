#!/usr/bin/env bash
# mac_admin.sh - macOS IT support health check
set -u
hdr() { echo; echo "===== $* ====="; }

hdr "OS version";             sw_vers
hdr "Hardware";               system_profiler SPHardwareDataType | grep -E "Model Name|Chip|Processor|Memory" 
hdr "Disks";                  diskutil list | head -20; df -h /
hdr "FileVault (encryption)"; fdesetup status 2>&1
hdr "Gatekeeper";             spctl --status 2>&1
hdr "SIP";                    csrutil status 2>&1
hdr "Firewall";               /usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate 2>&1
hdr "Pending updates";        softwareupdate --list 2>&1 | head -15
hdr "Local users (UID>=500)"; dscl . list /Users UniqueID | awk '$2 >= 500 {print $1, "(UID", $2")"}'
hdr "Network ports";          networksetup -listallhardwareports | head -15
hdr "Power settings";         pmset -g | head -15
hdr "launchd services (sample)"; launchctl list | head -10
hdr "Homebrew install test";  brew install --quiet tree >/dev/null 2>&1 && tree --version
echo; echo "Health check complete: $(date)"
