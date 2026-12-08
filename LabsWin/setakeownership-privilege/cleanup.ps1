#requires -RunAsAdministrator
# === LAB: deja la VM como estaba ===
$ErrorActionPreference = 'SilentlyContinue'
$target = 'C:\Windows\System32\Utilman.exe'

# 1. Revocar SeTakeOwnershipPrivilege a lowpriv
$sid = (New-Object System.Security.Principal.NTAccount('lowpriv')).Translate(
        [System.Security.Principal.SecurityIdentifier]).Value
$cfg = Join-Path $env:TEMP 'secpol_clean.cfg'
secedit /export /cfg $cfg /areas USER_RIGHTS | Out-Null
$lines = Get-Content $cfg
$lines = $lines -replace [regex]::Escape(",*$sid"),'' -replace [regex]::Escape("*$sid,"),'' -replace [regex]::Escape("*$sid"),''
Set-Content -Path $cfg -Value $lines -Encoding Unicode
secedit /configure /db "$env:WINDIR\security\local.sdb" /cfg $cfg /areas USER_RIGHTS | Out-Null
Remove-Item $cfg -Force

# 2. Restaurar Utilman.exe original y devolver propiedad/ACL a TrustedInstaller/SYSTEM
if (Test-Path 'C:\Users\Public\Utilman.exe.bak') {
    takeown /f $target | Out-Null
    icacls $target /grant "*S-1-5-32-544:F" | Out-Null
    Copy-Item 'C:\Users\Public\Utilman.exe.bak' $target -Force
    icacls $target /setowner "NT SERVICE\TrustedInstaller" | Out-Null
    icacls $target /remove:g "lowpriv" | Out-Null
    Remove-Item 'C:\Users\Public\Utilman.exe.bak' -Force
}
net user lowpriv /delete 2>$null
Write-Host "[+] Laboratorio limpiado (privilegio revocado, Utilman.exe restaurado, usuario borrado)." -ForegroundColor Green
