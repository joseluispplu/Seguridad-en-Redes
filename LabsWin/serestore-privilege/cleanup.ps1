#requires -RunAsAdministrator
# === LAB: deja la VM como estaba ===
$ErrorActionPreference = 'SilentlyContinue'
$sid = (New-Object System.Security.Principal.NTAccount('lowpriv')).Translate(
        [System.Security.Principal.SecurityIdentifier]).Value
$cfg = Join-Path $env:TEMP 'secpol_clean.cfg'
secedit /export /cfg $cfg /areas USER_RIGHTS | Out-Null
$lines = Get-Content $cfg
$lines = $lines -replace [regex]::Escape(",*$sid"),'' -replace [regex]::Escape("*$sid,"),'' -replace [regex]::Escape("*$sid"),''
Set-Content -Path $cfg -Value $lines -Encoding Unicode
secedit /configure /db "$env:WINDIR\security\local.sdb" /cfg $cfg /areas USER_RIGHTS | Out-Null
Remove-Item $cfg -Force

# Restaurar Utilman.exe desde el backup (por si se uso la via Image Hijack)
if (Test-Path 'C:\Users\Public\Utilman.exe.bak') {
    takeown /f C:\Windows\System32\Utilman.exe | Out-Null
    icacls C:\Windows\System32\Utilman.exe /grant "*S-1-5-32-544:F" | Out-Null
    Copy-Item 'C:\Users\Public\Utilman.exe.bak' 'C:\Windows\System32\Utilman.exe' -Force
    Remove-Item 'C:\Users\Public\Utilman.exe.bak' -Force
}
net user lowpriv /delete 2>$null
Write-Host "[+] Laboratorio limpiado (SeRestorePrivilege revocado, Utilman restaurado, usuario borrado)." -ForegroundColor Green
