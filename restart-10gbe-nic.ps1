$ErrorActionPreference = 'Continue'
Write-Host "=== Restarting Ethernet 4 (10GbE) ==="
Restart-NetAdapter -Name 'Ethernet 4' -Confirm:$false
Start-Sleep -Seconds 8
Write-Host ""
Write-Host "=== Adapter status ==="
Get-NetAdapter -Name 'Ethernet 4' | Select-Object Name, Status, LinkSpeed, MediaConnectionState | Format-Table -AutoSize
Write-Host ""
Write-Host "=== Renewing DHCP ==="
ipconfig /renew 'Ethernet 4' | Select-Object -Last 4
Write-Host ""
Write-Host "=== Test gateway ==="
$gw = Test-NetConnection 192.168.1.1 -InformationLevel Quiet -WarningAction SilentlyContinue
Write-Host "192.168.1.1 (gateway): $(if ($gw) {'REACHABLE'} else {'UNREACHABLE'})"
Write-Host ""
Write-Host "=== Test Tower ==="
$tw = Test-NetConnection 192.168.1.10 -InformationLevel Quiet -WarningAction SilentlyContinue
Write-Host "192.168.1.10 (Tower): $(if ($tw) {'REACHABLE'} else {'UNREACHABLE'})"
Write-Host ""
Write-Host "=== Test M: drive ==="
Write-Host "M:\Boot Drive Library exists: $(Test-Path 'M:\Boot Drive Library\')"
Write-Host ""
Write-Host "Done. Press Enter to close..."
$null = Read-Host
