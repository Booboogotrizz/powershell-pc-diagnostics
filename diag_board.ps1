Write-Host "=== MOTHERBOARD MODEL ==="
Get-CimInstance Win32_BaseBoard | Select-Object Manufacturer, Product, Version, SerialNumber | Format-List

Write-Host "=== BIOS DETAILS ==="
Get-CimInstance Win32_BIOS | Select-Object Manufacturer, Name, Version, SMBIOSBIOSVersion, ReleaseDate | Format-List

Write-Host "=== SYSTEM PRODUCT ==="
Get-CimInstance Win32_ComputerSystem | Select-Object Manufacturer, Model, SystemFamily, SystemSKUNumber | Format-List
