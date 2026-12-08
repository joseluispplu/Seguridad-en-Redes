# === ENUMERAR: ¿hay credenciales de autologon en claro en el registro? ===
# Ejecutar como el usuario SIN privilegios (p. ej. 'lowpriv').
# La clave Winlogon es legible por cualquier usuario: si AutoAdminLogon=1 y existe
# DefaultPassword, tenemos la contrasena de la cuenta de inicio automatico EN CLARO.
$ErrorActionPreference = 'SilentlyContinue'

$key = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon'
Write-Host "[*] Leyendo $key ...`n" -ForegroundColor Cyan

$wl   = Get-ItemProperty -Path $key
$auto = $wl.AutoAdminLogon
$user = $wl.DefaultUserName
$pass = $wl.DefaultPassword
$dom  = $wl.DefaultDomainName

if ($auto -eq '1' -and $pass) {
    Write-Host "[VULNERABLE] Autologon ACTIVADO con contrasena en claro:" -ForegroundColor Red
    Write-Host ("    Usuario : {0}\{1}" -f $dom, $user)
    Write-Host ("    Password: {0}" -f $pass)
} elseif ($auto -eq '1') {
    Write-Host "[i] Autologon activado pero sin DefaultPassword (¿credenciales en LSA?)." -ForegroundColor Yellow
} else {
    Write-Host "[OK] No hay autologon con contrasena en claro." -ForegroundColor Green
}

Write-Host "`n[i] Equivalente automatico:  winPEAS (seccion 'Autologon')  /  PrivescCheck" -ForegroundColor Yellow
Write-Host "[i] Manual:  reg query `"HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon`" /v DefaultPassword" -ForegroundColor Yellow
Write-Host "[i] Si sale [VULNERABLE], ejecuta exploit.ps1." -ForegroundColor Yellow
