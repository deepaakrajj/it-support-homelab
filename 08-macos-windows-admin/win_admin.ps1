# win_admin.ps1 - Windows desktop IT support health check
function Hdr($t) { Write-Output ""; Write-Output "===== $t =====" }

Hdr "OS version"
Get-CimInstance Win32_OperatingSystem | Select-Object Caption, Version, BuildNumber, OSArchitecture | Format-List

Hdr "Hardware"
Get-CimInstance Win32_ComputerSystem | Select-Object Manufacturer, Model, @{n='RAM_GB';e={[math]::Round($_.TotalPhysicalMemory/1GB,1)}} | Format-List
Get-CimInstance Win32_Processor | Select-Object Name, NumberOfCores | Format-List

Hdr "BIOS / firmware"
Get-CimInstance Win32_BIOS | Select-Object Manufacturer, SMBIOSBIOSVersion, ReleaseDate | Format-List

Hdr "Disk usage"
Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" | Select-Object DeviceID, @{n='Size_GB';e={[math]::Round($_.Size/1GB,1)}}, @{n='Free_GB';e={[math]::Round($_.FreeSpace/1GB,1)}}, @{n='Free_%';e={[math]::Round($_.FreeSpace/$_.Size*100,1)}} | Format-Table -AutoSize

Hdr "Windows Defender"
try { Get-MpComputerStatus | Select-Object AntivirusEnabled, RealTimeProtectionEnabled, AntivirusSignatureLastUpdated | Format-List } catch { "Defender status unavailable on this host" }

Hdr "Firewall profiles"
Get-NetFirewallProfile | Select-Object Name, Enabled | Format-Table -AutoSize

Hdr "Local users"
Get-LocalUser | Select-Object Name, Enabled, LastLogon | Format-Table -AutoSize

Hdr "Stopped auto-start services"
Get-CimInstance Win32_Service -Filter "StartMode='Auto' AND State='Stopped'" | Select-Object -First 10 Name, DisplayName | Format-Table -AutoSize

Hdr "Network adapters"
Get-NetIPConfiguration | Select-Object InterfaceAlias, @{n='IPv4';e={$_.IPv4Address.IPAddress}} | Format-Table -AutoSize

Hdr "Recently installed updates"
Get-HotFix | Sort-Object InstalledOn -Descending | Select-Object -First 5 HotFixID, Description, InstalledOn | Format-Table -AutoSize

Write-Output ""
Write-Output "Health check complete: $(Get-Date)"
