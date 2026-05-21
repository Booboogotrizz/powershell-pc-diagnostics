# Crash Diagnostics Script

Write-Host "=== UNEXPECTED SHUTDOWNS / KERNEL POWER / BUGCHECK EVENTS ===" -ForegroundColor Cyan
Get-WinEvent -LogName System -ErrorAction SilentlyContinue |
    Where-Object { $_.Id -in @(41, 1001, 6008) } |
    Select-Object -First 20 TimeCreated, Id, @{N='Level';E={$_.LevelDisplayName}}, @{N='Msg';E={$_.Message.Substring(0, [Math]::Min(400, $_.Message.Length))}} |
    Format-List

Write-Host "`n=== SYSTEM CRITICAL/ERROR EVENTS (Last 72 hours) ===" -ForegroundColor Cyan
$since = (Get-Date).AddHours(-72)
Get-WinEvent -LogName System -ErrorAction SilentlyContinue |
    Where-Object { $_.Level -in @(1, 2) -and $_.TimeCreated -gt $since } |
    Select-Object -First 30 TimeCreated, Id, @{N='Level';E={$_.LevelDisplayName}}, @{N='Source';E={$_.ProviderName}}, @{N='Msg';E={$_.Message.Substring(0, [Math]::Min(300, $_.Message.Length))}} |
    Format-List

Write-Host "`n=== APPLICATION CRITICAL/ERROR EVENTS (Last 72 hours) ===" -ForegroundColor Cyan
Get-WinEvent -LogName Application -ErrorAction SilentlyContinue |
    Where-Object { $_.Level -in @(1, 2) -and $_.TimeCreated -gt $since } |
    Select-Object -First 20 TimeCreated, Id, @{N='Level';E={$_.LevelDisplayName}}, @{N='Source';E={$_.ProviderName}}, @{N='Msg';E={$_.Message.Substring(0, [Math]::Min(300, $_.Message.Length))}} |
    Format-List

Write-Host "`n=== MINIDUMP FILES ===" -ForegroundColor Cyan
Get-ChildItem -Path 'C:\Windows\Minidump' -ErrorAction SilentlyContinue |
    Sort-Object LastWriteTime -Descending |
    Select-Object Name, LastWriteTime, @{N='SizeKB';E={[math]::Round($_.Length / 1KB, 1)}} |
    Format-Table -AutoSize

Write-Host "`n=== MEMORY DIAGNOSTICS RESULTS ===" -ForegroundColor Cyan
Get-WinEvent -LogName Application -ErrorAction SilentlyContinue |
    Where-Object { $_.ProviderName -eq 'Microsoft-Windows-MemoryDiagnostics-Results' } |
    Select-Object -First 5 TimeCreated, @{N='Msg';E={$_.Message}} |
    Format-List

Write-Host "`n=== DISK ERRORS (DISK, NTFS, storport) ===" -ForegroundColor Cyan
Get-WinEvent -LogName System -ErrorAction SilentlyContinue |
    Where-Object { $_.ProviderName -in @('disk','Ntfs','storport','nvme','nvraid') -and $_.Level -in @(1,2,3) } |
    Select-Object -First 20 TimeCreated, @{N='Source';E={$_.ProviderName}}, Id, @{N='Msg';E={$_.Message.Substring(0, [Math]::Min(300, $_.Message.Length))}} |
    Format-List

Write-Host "`n=== DRIVER / HARDWARE ERRORS ===" -ForegroundColor Cyan
Get-WinEvent -LogName System -ErrorAction SilentlyContinue |
    Where-Object { $_.Level -in @(1,2) -and $_.ProviderName -match 'driver|hardware|whea|pci' } |
    Select-Object -First 20 TimeCreated, @{N='Source';E={$_.ProviderName}}, Id, @{N='Msg';E={$_.Message.Substring(0, [Math]::Min(300, $_.Message.Length))}} |
    Format-List

Write-Host "`n=== WHEA (Hardware Error Architecture) Events ===" -ForegroundColor Cyan
Get-WinEvent -LogName 'System' -ErrorAction SilentlyContinue |
    Where-Object { $_.ProviderName -match 'WHEA' } |
    Select-Object -First 10 TimeCreated, @{N='Source';E={$_.ProviderName}}, Id, @{N='Msg';E={$_.Message.Substring(0, [Math]::Min(400, $_.Message.Length))}} |
    Format-List
