#requires -RunAsAdministrator
# === LAB: concede SeBackupPrivilege a un usuario sin privilegios ===
# Ejecutar COMO ADMINISTRADOR en una VM de laboratorio aislada.
# SeBackupPrivilege permite LEER cualquier fichero saltandose las ACL
# (semantica de copia de seguridad) -> volcar las hives SAM/SYSTEM/SECURITY.
$ErrorActionPreference = 'Stop'

# 1. Usuario sin privilegios de practica
net user lowpriv 'Lab12345!' /add 2>$null

# 2. SID del usuario
$sid = (New-Object System.Security.Principal.NTAccount('lowpriv')).Translate(
        [System.Security.Principal.SecurityIdentifier]).Value
Write-Host "[*] SID de lowpriv: $sid" -ForegroundColor Cyan

# 3. Exportar la politica de derechos de usuario
$cfg = Join-Path $env:TEMP 'secpol.cfg'
secedit /export /cfg $cfg /areas USER_RIGHTS | Out-Null

# 4. Anadir el SID a SeBackupPrivilege (lo crea si no existe)
$lines = Get-Content $cfg
if ($lines -match '^SeBackupPrivilege')  {
    $lines = $lines -replace '^(SeBackupPrivilege\s*=\s*.*)$', "`$1,*$sid"
} else {
    $lines = $lines -replace '(\[Privilege Rights\])', "`$1`r`nSeBackupPrivilege = *$sid"
}
Set-Content -Path $cfg -Value $lines -Encoding Unicode

# 5. Aplicar la politica
secedit /configure /db "$env:WINDIR\security\local.sdb" /cfg $cfg /areas USER_RIGHTS | Out-Null
Remove-Item $cfg -Force -ErrorAction SilentlyContinue

# UAC FILTRA este privilegio en un inicio de sesion INTERACTIVO (token filtrado, como a un admin):
# en la consola whoami /priv no lo mostraria. Se ve entrando por RED: WinRM.
Enable-PSRemoting -Force -SkipNetworkProfileCheck | Out-Null
Add-LocalGroupMember -SID 'S-1-5-32-580' -Member lowpriv -ErrorAction SilentlyContinue   # Usuarios de administracion remota

Write-Host "`n[+] SeBackupPrivilege concedido a 'lowpriv'." -ForegroundColor Green
Write-Host "[i] IMPORTANTE: en la consola UAC filtra el privilegio. Entra por WinRM:" -ForegroundColor Yellow
Write-Host "      desde Kali:  evil-winrm -i <IP> -u lowpriv -p 'Lab12345!'" -ForegroundColor Yellow
Write-Host "      en la VM:    Enter-PSSession localhost -Credential lowpriv" -ForegroundColor Yellow
