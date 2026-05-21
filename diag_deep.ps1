# Deep crash diagnostics

Write-Host "=== BUGCHECK / STOP CODES (Event 1001) ===" -ForegroundColor Cyan
Get-WinEvent -LogName Application -ErrorAction SilentlyContinue |
    Where-Object { $_.Id -eq 1001 -and $_.ProviderName -match 'Windows Error' } |
    Select-Object -First 10 TimeCreated, @{N='Msg';E={$_.Message}} |
    Format-List

Write-Host "`n=== KERNEL-41 DETAILED (with BugcheckCode) ===" -ForegroundColor Cyan
Get-WinEvent -LogName System -ErrorAction SilentlyContinue |
    Where-Object { $_.Id -eq 41 } |
    Select-Object -First 10 TimeCreated, @{N='Xml';E={$_.ToXml()}} |
    Format-List

Write-Host "`n=== CRASH DUMP CONFIGURATION ===" -ForegroundColor Cyan
$key = 'HKLM:\SYSTEM\CurrentControlSet\Control\CrashControl'
Get-ItemProperty $key | Select-Object CrashDumpEnabled, DumpFile, MiniDumpDir, AutoReboot | Format-List

Write-Host "`n=== DISK TO PHYSICAL DRIVE MAPPING ===" -ForegroundColor Cyan
Get-Partition | Select-Object DiskNumber, PartitionNumber, DriveLetter, Size, @{N='Type';E={$_.Type}} | Sort-Object DiskNumber, PartitionNumber | Format-Table -AutoSize

Write-Host "`n=== PHYSICAL DISK DETAILS ===" -ForegroundColor Cyan
Get-PhysicalDisk | Select-Object DeviceId, FriendlyName, MediaType, HealthStatus, OperationalStatus, @{N='SizeGB';E={[math]::Round($_.Size/1GB,1)}}, BusType | Sort-Object DeviceId | Format-Table -AutoSize

Write-Host "`n=== PAGEFILE LOCATION ===" -ForegroundColor Cyan
Get-CimInstance Win32_PageFileSetting | Format-Table -AutoSize
Get-CimInstance Win32_PageFileUsage | Format-Table -AutoSize

Write-Host "`n=== NVIDIA GPU DRIVER EVENTS ===" -ForegroundColor Cyan
Get-WinEvent -LogName System -ErrorAction SilentlyContinue |
    Where-Object { $_.ProviderName -match 'nvlddmkm|nvidia|display' -and $_.Level -in @(1,2,3) } |
    Select-Object -First 20 TimeCreated, @{N='Source';E={$_.ProviderName}}, Id, @{N='Msg';E={$_.Message.Substring(0, [Math]::Min(300, $_.Message.Length))}} |
    Format-List

Write-Host "`n=== DISPLAY/GPU EVENTS (System) ===" -ForegroundColor Cyan
Get-WinEvent -LogName System -ErrorAction SilentlyContinue |
    Where-Object { $_.Id -in @(4101, 13, 14) } |
    Select-Object -First 10 TimeCreated, Id, @{N='Source';E={$_.ProviderName}}, @{N='Msg';E={$_.Message.Substring(0, [Math]::Min(300, $_.Message.Length))}} |
    Format-List

Write-Host "`n=== POWER / THERMAL EVENTS ===" -ForegroundColor Cyan
Get-WinEvent -LogName System -ErrorAction SilentlyContinue |
    Where-Object { $_.ProviderName -match 'power|thermal|acpi' -and $_.Level -in @(1,2,3) } |
    Select-Object -First 20 TimeCreated, @{N='Source';E={$_.ProviderName}}, Id, @{N='Msg';E={$_.Message.Substring(0, [Math]::Min(300, $_.Message.Length))}} |
    Format-List

Write-Host "`n=== MSI AFTERBURNER / RTCORE64 (known BSOD cause) ===" -ForegroundColor Cyan
Get-Service -Name 'RTCore64' -ErrorAction SilentlyContinue | Format-List
Get-Process -Name 'MSIAfterburner' -ErrorAction SilentlyContinue | Select-Object Name, Id, CPU, WorkingSet | Format-Table

Write-Host "`n=== DISK 2 (Harddisk3 paging errors) - identify which disk ===" -ForegroundColor Cyan
Get-WmiObject -Class Win32_DiskDrive | Select-Object Index, Model, SerialNumber, InterfaceType, @{N='SizeGB';E={[math]::Round($_.Size/1GB,1)}} | Sort-Object Index | Format-Table -AutoSize

Write-Host "`n=== RECENT SYSTEM EVENTS BEFORE CRASH (4:11 PM crash) ===" -ForegroundColor Cyan
$crashTime = [datetime]"2026-03-12 16:11:20"
Get-WinEvent -LogName System -ErrorAction SilentlyContinue |
    Where-Object { $_.TimeCreated -ge $crashTime.AddMinutes(-10) -and $_.TimeCreated -le $crashTime.AddMinutes(2) } |
    Select-Object TimeCreated, Id, @{N='Source';E={$_.ProviderName}}, @{N='Level';E={$_.LevelDisplayName}}, @{N='Msg';E={$_.Message.Substring(0,[Math]::Min(200,$_.Message.Length))}} |
    Sort-Object TimeCreated |
    Format-List

Write-Host "`n=== RECENT SYSTEM EVENTS BEFORE CRASH (4:34 PM crash) ===" -ForegroundColor Cyan
$crashTime2 = [datetime]"2026-03-12 16:34:10"
Get-WinEvent -LogName System -ErrorAction SilentlyContinue |
    Where-Object { $_.TimeCreated -ge $crashTime2.AddMinutes(-10) -and $_.TimeCreated -le $crashTime2.AddMinutes(2) } |
    Select-Object TimeCreated, Id, @{N='Source';E={$_.ProviderName}}, @{N='Level';E={$_.LevelDisplayName}}, @{N='Msg';E={$_.Message.Substring(0,[Math]::Min(200,$_.Message.Length))}} |
    Sort-Object TimeCreated |
    Format-List
