# Check for ASUS update tools
Write-Host "=== ASUS Tools Installed ==="
$paths = @(
    "C:\Program Files (x86)\ASUS\ARMOURY CRATE Lite Service",
    "C:\Program Files\ASUS\ARMOURY CRATE Lite Service",
    "C:\Program Files (x86)\ASUS\AI Suite III",
    "C:\Program Files\ASUS\AI Suite III",
    "C:\Windows\System32\AsusSetup.exe"
)
foreach ($p in $paths) {
    if (Test-Path $p) { Write-Host "FOUND: $p" }
}

Get-Process | Where-Object { $_.Name -match 'armoury|asus|aura' } | Select-Object Name, Id | Format-Table

# Check installed apps
Get-ItemProperty "HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*",
                 "HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*" -ErrorAction SilentlyContinue |
    Where-Object { $_.DisplayName -match 'armoury|asus|aura' } |
    Select-Object DisplayName, DisplayVersion |
    Format-Table -AutoSize
