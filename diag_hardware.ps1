# Hardware info for crash diagnosis

Write-Host "=== SYSTEM INFO ===" -ForegroundColor Cyan
$cs = Get-CimInstance Win32_ComputerSystem
Write-Host "Manufacturer: $($cs.Manufacturer)"
Write-Host "Model: $($cs.Model)"
Write-Host "Total RAM: $([math]::Round($cs.TotalPhysicalMemory/1GB,2)) GB"

Write-Host "`n=== CPU ===" -ForegroundColor Cyan
Get-CimInstance Win32_Processor | Select-Object Name, MaxClockSpeed, NumberOfCores, NumberOfLogicalProcessors | Format-List

Write-Host "`n=== GPU ===" -ForegroundColor Cyan
Get-CimInstance Win32_VideoController | Select-Object Name, DriverVersion, DriverDate, VideoModeDescription | Format-List

Write-Host "`n=== DISK HEALTH (SMART via Get-PhysicalDisk) ===" -ForegroundColor Cyan
Get-PhysicalDisk | Select-Object FriendlyName, MediaType, HealthStatus, OperationalStatus, Size | Format-Table -AutoSize

Write-Host "`n=== TEMPERATURES / SENSORS (via OpenHardwareMonitor WMI if available) ===" -ForegroundColor Cyan
Get-WmiObject -Namespace root\OpenHardwareMonitor -Class Sensor -ErrorAction SilentlyContinue |
    Where-Object { $_.SensorType -eq 'Temperature' } |
    Select-Object Name, Value, Min, Max |
    Format-Table -AutoSize

Write-Host "`n=== BIOS / FIRMWARE ===" -ForegroundColor Cyan
Get-CimInstance Win32_BIOS | Select-Object Manufacturer, Name, Version, ReleaseDate | Format-List

Write-Host "`n=== RECENT DRIVER INSTALLS/UPDATES ===" -ForegroundColor Cyan
Get-WinEvent -LogName System -ErrorAction SilentlyContinue |
    Where-Object { $_.Id -eq 7045 -or ($_.ProviderName -match 'driver' -and $_.Id -in @(7036,7040)) } |
    Select-Object -First 20 TimeCreated, @{N='Msg';E={$_.Message.Substring(0, [Math]::Min(300, $_.Message.Length))}} |
    Format-List

Write-Host "`n=== UPTIME / LAST BOOT ===" -ForegroundColor Cyan
$lastBoot = (Get-CimInstance Win32_OperatingSystem).LastBootUpTime
Write-Host "Last Boot: $lastBoot"
Write-Host "Uptime: $((Get-Date) - $lastBoot)"

Write-Host "`n=== MEMORY SLOTS ===" -ForegroundColor Cyan
Get-CimInstance Win32_PhysicalMemory | Select-Object BankLabel, DeviceLocator, Capacity, Speed, Manufacturer, PartNumber | Format-Table -AutoSize

Write-Host "`n=== PAGEFILE ===" -ForegroundColor Cyan
Get-CimInstance Win32_PageFileUsage | Select-Object Name, AllocatedBaseSize, CurrentUsage, PeakUsage | Format-Table -AutoSize
