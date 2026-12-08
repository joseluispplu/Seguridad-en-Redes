# === LAB: comprobar SeManageVolumePrivilege (como 'lowpriv') ===
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "[*] Mis privilegios (busco SeManageVolumePrivilege):" -ForegroundColor Cyan
whoami /priv | Select-String 'SeManageVolumePrivilege'
if (whoami /priv | Select-String 'SeManageVolumePrivilege') {
    Write-Host "[+] Tengo SeManageVolumePrivilege." -ForegroundColor Green
} else {
    Write-Host "[!] No aparece en el token. Cierra sesion y vuelve a entrar." -ForegroundColor Yellow
}
Write-Host "`n[*] ACL actual de C:\Windows (¿puede 'Users' escribir? AHORA no):" -ForegroundColor Cyan
icacls C:\Windows | Select-String 'Usuarios|Users'
Write-Host "[i] El exploit fijara una DACL permisiva sobre C:\Windows -> podras soltar una DLL hijack. Sigue con exploit.ps1." -ForegroundColor Yellow
