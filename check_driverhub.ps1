# Find ASUS DriverHub location and check for BIOS download info
$dhPaths = @(
    "$env:LOCALAPPDATA\ASUS\DriverHub",
    "$env:PROGRAMDATA\ASUS\DriverHub",
    "$env:PROGRAMFILES\ASUS\DriverHub",
    "${env:PROGRAMFILES(X86)}\ASUS\DriverHub"
)

foreach ($p in $dhPaths) {
    if (Test-Path $p) {
        Write-Host "Found DriverHub dir: $p"
        Get-ChildItem $p -Recurse -ErrorAction SilentlyContinue |
            Where-Object { $_.Extension -in '.zip','.cap','.json','.txt','.log' -or $_.Name -match 'bios|1627' } |
            Select-Object FullName, LastWriteTime, @{N='SizeKB';E={[math]::Round($_.Length/1KB,1)}} |
            Format-Table -AutoSize
    }
}

# Check process to find executable path
$proc = Get-Process 'ASUS DriverHub' -ErrorAction SilentlyContinue
if ($proc) {
    Write-Host "DriverHub process path: $($proc.Path)"
    Write-Host "DriverHub working dir: $(Split-Path $proc.Path)"
}

# Also check for any BIOS zip in Downloads, Temp, etc.
Write-Host "`nSearching for any existing BIOS files..."
Get-ChildItem "$env:USERPROFILE\Downloads" -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -match 'X870|BIOS|1627|A5569' } |
    Select-Object Name, LastWriteTime | Format-Table
