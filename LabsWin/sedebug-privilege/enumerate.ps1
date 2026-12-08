# === LAB: comprobar SeDebugPrivilege (como 'lowpriv') ===
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "[*] Mis privilegios (busco SeDebugPrivilege):" -ForegroundColor Cyan
whoami /priv | Select-String 'SeDebugPrivilege'
if (whoami /priv | Select-String 'SeDebugPrivilege') {
    Write-Host "[+] Tengo SeDebugPrivilege (aunque salga 'Disabled', se habilita desde el proceso)." -ForegroundColor Green
} else {
    Write-Host "[!] No aparece en el token. Entra por WinRM (evil-winrm / Enter-PSSession): en consola UAC lo filtra." -ForegroundColor Yellow
}
Write-Host "`n[*] Procesos de SYSTEM jugosos (objetivo de inyeccion / robo de token):" -ForegroundColor Cyan
Get-Process winlogon, lsass, services -ErrorAction SilentlyContinue |
    Select-Object Name, Id | Format-Table -Auto
Write-Host "[i] Con SeDebug puedes abrir esos PID aunque seas lowpriv. Sigue con exploit.ps1." -ForegroundColor Yellow
