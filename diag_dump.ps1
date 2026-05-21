if (Test-Path 'C:\Windows\MEMORY.DMP') {
    $f = Get-Item 'C:\Windows\MEMORY.DMP'
    Write-Host "Memory dump found: LastWrite=$($f.LastWriteTime)  Size=$([math]::Round($f.Length/1MB,0)) MB"
} else {
    Write-Host "No MEMORY.DMP found"
}

$miniFiles = Get-ChildItem 'C:\Windows\Minidump' -ErrorAction SilentlyContinue
Write-Host "Minidump count: $($miniFiles.Count)"

# Check RAM speed (actual running speed)
$ram = Get-CimInstance Win32_PhysicalMemory
foreach ($stick in $ram) {
    Write-Host "RAM: $($stick.DeviceLocator)  Speed=$($stick.Speed)  ConfiguredClockSpeed=$($stick.ConfiguredClockSpeed)  ConfiguredVoltage=$($stick.ConfiguredVoltage)"
}

# Check if DOCP/XMP might be active (compare Speed vs ConfiguredClockSpeed)
Write-Host ""
Write-Host "CPU Current Speed check:"
Get-CimInstance Win32_Processor | Select-Object Name, MaxClockSpeed, CurrentClockSpeed | Format-Table

# Check MSI Afterburner process
Write-Host "MSI Afterburner running:"
Get-Process MSIAfterburner -ErrorAction SilentlyContinue | Select-Object Name, Id, CPU | Format-Table

# Check if pagefile is on the KingSpec USB drive
Write-Host "All pagefile settings:"
Get-CimInstance Win32_PageFileSetting | Format-Table
