# === LAB: comprobar SeRestorePrivilege (como 'lowpriv') ===
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "[*] Mis privilegios (busco SeRestorePrivilege):" -ForegroundColor Cyan
whoami /priv | Select-String 'SeRestorePrivilege'
if (whoami /priv | Select-String 'SeRestorePrivilege') {
    Write-Host "[+] Tengo SeRestorePrivilege (se habilita desde el proceso aunque salga Disabled)." -ForegroundColor Green
} else {
    Write-Host "[!] No aparece en el token. Entra por WinRM (evil-winrm / Enter-PSSession): en consola UAC lo filtra." -ForegroundColor Yellow
}
Write-Host "`n[*] Objetivos tipicos (binarios/servicios que corren como SYSTEM):" -ForegroundColor Cyan
Write-Host "    C:\Windows\System32\Utilman.exe  ·  sethc.exe  ·  binarios de servicios bajo HKLM\...\Services" -ForegroundColor Gray
Write-Host "[i] Sin el privilegio NO puedes escribir ahi; con el (semantica restore) si. Sigue con exploit.ps1." -ForegroundColor Yellow
