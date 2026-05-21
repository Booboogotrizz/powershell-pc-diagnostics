$drive = Get-PSDrive H -ErrorAction SilentlyContinue
if ($drive) {
    $vol = Get-Volume -DriveLetter H -ErrorAction SilentlyContinue
    Write-Host "Drive H: exists"
    Write-Host "FileSystem: $($vol.FileSystem)"
    Write-Host "FileSystemLabel: $($vol.FileSystemLabel)"
    Write-Host "SizeGB: $([math]::Round($vol.Size/1GB,1))"
    Write-Host "FreeGB: $([math]::Round($vol.SizeRemaining/1GB,1))"
    Write-Host "DriveType: $($vol.DriveType)"
} else {
    Write-Host "Drive H: not found"
}
