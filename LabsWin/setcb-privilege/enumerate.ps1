# === LAB: comprobar SeTcbPrivilege (como 'lowpriv') ===
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "[*] Mis privilegios (busco SeTcbPrivilege):" -ForegroundColor Cyan
whoami /priv | Select-String 'SeTcbPrivilege'
if (whoami /priv | Select-String 'SeTcbPrivilege') {
    Write-Host "[+] Tengo SeTcbPrivilege (Act as part of the operating system)." -ForegroundColor Green
} else {
    Write-Host "[!] No aparece en el token. Entra por WinRM (evil-winrm / Enter-PSSession): en consola UAC lo filtra." -ForegroundColor Yellow
}
Write-Host "`n[*] Pertenencia ANTES de explotar (deberia ser solo Domain Users / Remote Management):" -ForegroundColor Cyan
net user lowpriv | Select-String 'Local Group|Global Group|Membership|Miembros del grupo'
Write-Host "`n[*] Miembros actuales de Administradores (lowpriv NO deberia estar):" -ForegroundColor Cyan
net localgroup Administradores 2>$null
net localgroup Administrators  2>$null
Write-Host "[i] Sigue con exploit.ps1 para pasar de Domain User a admin local con tcb.exe." -ForegroundColor Yellow
