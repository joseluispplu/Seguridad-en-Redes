# === LAB: comprobar SeTakeOwnershipPrivilege (como 'lowpriv') ===
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "[*] Mis privilegios (busco SeTakeOwnershipPrivilege):" -ForegroundColor Cyan
whoami /priv | Select-String 'SeTakeOwnershipPrivilege'
if (whoami /priv | Select-String 'SeTakeOwnershipPrivilege') {
    Write-Host "[+] Tengo SeTakeOwnershipPrivilege." -ForegroundColor Green
} else {
    Write-Host "[!] No aparece en el token. Entra por WinRM (evil-winrm / Enter-PSSession): en consola UAC lo filtra." -ForegroundColor Yellow
}
Write-Host "`n[*] Objetivo del lab (binario lanzado por SYSTEM desde la pantalla de bloqueo):" -ForegroundColor Cyan
$u = 'C:\Windows\System32\Utilman.exe'
cmd /c "dir `"$u`"" 2>$null
Write-Host "    Propietario actual:" -ForegroundColor Gray
(Get-Acl $u).Owner
Write-Host "[i] Ahora NO puedes escribirlo. Con SeTakeOwnership tomaras la propiedad. Sigue con exploit.ps1." -ForegroundColor Yellow
