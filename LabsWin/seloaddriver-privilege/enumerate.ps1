# === LAB: comprobar SeLoadDriverPrivilege (como 'lowpriv') ===
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "[*] Mis privilegios (busco SeLoadDriverPrivilege):" -ForegroundColor Cyan
whoami /priv | Select-String 'SeLoadDriverPrivilege'
if (whoami /priv | Select-String 'SeLoadDriverPrivilege') {
    Write-Host "[+] Tengo SeLoadDriverPrivilege -> puedo cargar drivers con NtLoadDriver." -ForegroundColor Green
} else {
    Write-Host "[!] No aparece en el token. Entra por WinRM (evil-winrm / Enter-PSSession): en consola UAC lo filtra." -ForegroundColor Yellow
}
Write-Host "`n[*] DSE / firma de drivers (en x64 el driver a cargar debe estar FIRMADO):" -ForegroundColor Cyan
Write-Host "    Capcom.sys es un driver legitimo FIRMADO pero vulnerable -> sirve de vehiculo." -ForegroundColor Gray
Write-Host "[i] El alumno aporta: EoPLoadDriver.exe, Capcom.sys y ExploitCapcom.exe. Sigue con exploit.ps1." -ForegroundColor Yellow
