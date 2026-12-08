#requires -RunAsAdministrator
# === LAB: concede SeTakeOwnershipPrivilege a un usuario sin privilegios ===
# Ejecutar COMO ADMINISTRADOR en una VM de laboratorio aislada. Solo educativo.
# SeTakeOwnershipPrivilege permite TOMAR LA PROPIEDAD de cualquier objeto asegurable.
# Siendo dueno puedes reescribir su DACL, darte control total y modificar el fichero/clave
# (p. ej. un binario que corre como SYSTEM) -> SYSTEM. Se demuestra con built-ins (takeown/icacls).
$ErrorActionPreference = 'Stop'

net user lowpriv 'Lab12345!' /add 2>$null
$sid = (New-Object System.Security.Principal.NTAccount('lowpriv')).Translate(
        [System.Security.Principal.SecurityIdentifier]).Value
Write-Host "[*] SID de lowpriv: $sid" -ForegroundColor Cyan

$cfg = Join-Path $env:TEMP 'secpol.cfg'
secedit /export /cfg $cfg /areas USER_RIGHTS | Out-Null
$lines = Get-Content $cfg
if ($lines -match '^SeTakeOwnershipPrivilege') {
    $lines = $lines -replace '^(SeTakeOwnershipPrivilege\s*=\s*.*)$', "`$1,*$sid"
} else {
    $lines = $lines -replace '(\[Privilege Rights\])', "`$1`r`nSeTakeOwnershipPrivilege = *$sid"
}
Set-Content -Path $cfg -Value $lines -Encoding Unicode
secedit /configure /db "$env:WINDIR\security\local.sdb" /cfg $cfg /areas USER_RIGHTS | Out-Null
Remove-Item $cfg -Force -ErrorAction SilentlyContinue

# UAC FILTRA este privilegio en un inicio de sesion INTERACTIVO (token filtrado, como a un admin):
# en la consola whoami /priv no lo mostraria. Se ve entrando por RED: WinRM.
Enable-PSRemoting -Force -SkipNetworkProfileCheck | Out-Null
Add-LocalGroupMember -SID 'S-1-5-32-580' -Member lowpriv -ErrorAction SilentlyContinue   # Usuarios de administracion remota

# Backup de Utilman.exe (objetivo del lab); cleanup lo restaura
if (-not (Test-Path 'C:\Users\Public\Utilman.exe.bak')) {
    Copy-Item 'C:\Windows\System32\Utilman.exe' 'C:\Users\Public\Utilman.exe.bak' -Force
}

Write-Host "`n[+] SeTakeOwnershipPrivilege concedido a 'lowpriv'. (Backup de Utilman.exe guardado)" -ForegroundColor Green
Write-Host "[i] IMPORTANTE: en la consola UAC filtra el privilegio. Entra por WinRM:" -ForegroundColor Yellow
Write-Host "      desde Kali:  evil-winrm -i <IP> -u lowpriv -p 'Lab12345!'" -ForegroundColor Yellow
Write-Host "      en la VM:    Enter-PSSession localhost -Credential lowpriv" -ForegroundColor Yellow
Write-Host "[i] Luego: enumerate.ps1  y  exploit.ps1." -ForegroundColor Yellow
