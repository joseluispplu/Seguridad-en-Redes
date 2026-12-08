# === ENUMERAR: ¿hay credenciales guardadas reutilizables? ===
# Ejecutar como 'lowpriv'.
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "[*] Credenciales almacenadas (Administrador de credenciales):" -ForegroundColor Cyan
$list = cmdkey /list
$list

if ($list -match 'labadmin' -or $list -match 'interactive=') {
    Write-Host "`n[VULNERABLE] Hay credenciales guardadas (p. ej. de 'labadmin')." -ForegroundColor Red
    Write-Host "[i] Reutilizables con:  runas /savecred /user:<EQUIPO>\labadmin ""cmd""   (sin pedir password)" -ForegroundColor Yellow
} else {
    Write-Host "`n[OK] No se ven credenciales reutilizables para una cuenta privilegiada." -ForegroundColor Green
}

Write-Host "`n[i] Automatico: winPEAS (seccion 'Cmdkey /list' / 'Stored Credentials'), PrivescCheck." -ForegroundColor Yellow
Write-Host "[i] Si aparece una cuenta admin, ejecuta exploit.ps1." -ForegroundColor Yellow
