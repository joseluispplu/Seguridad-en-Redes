#requires -RunAsAdministrator
# === LAB: concede SeManageVolumePrivilege a un usuario sin privilegios ===
# Ejecutar COMO ADMINISTRADOR en una VM de laboratorio aislada. Solo educativo.
# SeManageVolumePrivilege (gestion de volumen) se puede abusar para obtener ESCRITURA sobre
# ficheros arbitrarios: el exploit publico fija una DACL permisiva sobre C:\Windows -> puedes
# soltar una DLL que un proceso SYSTEM cargue (DLL hijack) -> SYSTEM.
# >>> HAZ UNA INSTANTANEA DE LA VM ANTES: el exploit cambia las ACL de todo C: y no hay vuelta atras limpia.
$ErrorActionPreference = 'Stop'

net user lowpriv 'Lab12345!' /add 2>$null
$sid = (New-Object System.Security.Principal.NTAccount('lowpriv')).Translate(
        [System.Security.Principal.SecurityIdentifier]).Value
Write-Host "[*] SID de lowpriv: $sid" -ForegroundColor Cyan

$cfg = Join-Path $env:TEMP 'secpol.cfg'
secedit /export /cfg $cfg /areas USER_RIGHTS | Out-Null
$lines = Get-Content $cfg
if ($lines -match '^SeManageVolumePrivilege') {
    $lines = $lines -replace '^(SeManageVolumePrivilege\s*=\s*.*)$', "`$1,*$sid"
} else {
    $lines = $lines -replace '(\[Privilege Rights\])', "`$1`r`nSeManageVolumePrivilege = *$sid"
}
Set-Content -Path $cfg -Value $lines -Encoding Unicode
secedit /configure /db "$env:WINDIR\security\local.sdb" /cfg $cfg /areas USER_RIGHTS | Out-Null
Remove-Item $cfg -Force -ErrorAction SilentlyContinue

Write-Host "`n[+] SeManageVolumePrivilege concedido a 'lowpriv'." -ForegroundColor Green
Write-Host "[i] IMPORTANTE: cierra sesion y vuelve a entrar como 'lowpriv' para que el token lo recoja." -ForegroundColor Yellow
Write-Host "[i] Luego: enumerate.ps1  y  exploit.ps1 (SeManageVolumeExploit + DLL hijack)." -ForegroundColor Yellow
