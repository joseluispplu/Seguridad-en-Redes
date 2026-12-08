#requires -RunAsAdministrator
# === LAB: deja la VM como estaba ===
$ErrorActionPreference = 'SilentlyContinue'
$sid = (New-Object System.Security.Principal.NTAccount('lowpriv')).Translate(
        [System.Security.Principal.SecurityIdentifier]).Value

# 1) revocar SeTcbPrivilege
$cfg = Join-Path $env:TEMP 'secpol_clean.cfg'
secedit /export /cfg $cfg /areas USER_RIGHTS | Out-Null
$lines = Get-Content $cfg
$lines = $lines -replace [regex]::Escape(",*$sid"),'' -replace [regex]::Escape("*$sid,"),'' -replace [regex]::Escape("*$sid"),''
Set-Content -Path $cfg -Value $lines -Encoding Unicode
secedit /configure /db "$env:WINDIR\security\local.sdb" /cfg $cfg /areas USER_RIGHTS | Out-Null
Remove-Item $cfg -Force

# 2) sacar a lowpriv de Administradores (por si el exploit lo metio) y borrar el usuario
net localgroup Administradores lowpriv /delete 2>$null
net localgroup Administrators  lowpriv /delete 2>$null
net user lowpriv /delete 2>$null

# 3) borrar restos del servicio del exploit, por si quedara
sc.exe delete AAATcb 2>$null | Out-Null

Write-Host "[+] Laboratorio limpiado (SeTcbPrivilege revocado, lowpriv fuera de Administradores y borrado)." -ForegroundColor Green
