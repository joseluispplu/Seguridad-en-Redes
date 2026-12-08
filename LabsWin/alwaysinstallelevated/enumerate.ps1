# === ENUMERAR: ¿es explotable AlwaysInstallElevated? ===
# Ejecutar como el usuario SIN privilegios (p. ej. 'lowpriv').
# CLAVE: debe estar a 1 en HKLM **Y** en HKCU. Si falta una, NO es explotable.
$ErrorActionPreference = 'SilentlyContinue'
$path = 'SOFTWARE\Policies\Microsoft\Windows\Installer'

$hklm = (Get-ItemProperty -Path "HKLM:\$path" -Name AlwaysInstallElevated).AlwaysInstallElevated
$hkcu = (Get-ItemProperty -Path "HKCU:\$path" -Name AlwaysInstallElevated).AlwaysInstallElevated
Write-Host ("[*] HKLM AlwaysInstallElevated = {0}" -f $(if($null -ne $hklm){$hklm}else{'(ausente)'})) -ForegroundColor Cyan
Write-Host ("[*] HKCU AlwaysInstallElevated = {0}" -f $(if($null -ne $hkcu){$hkcu}else{'(ausente)'})) -ForegroundColor Cyan

if ($hklm -eq 1 -and $hkcu -eq 1) {
    Write-Host "[VULNERABLE] Ambas a 1 -> cualquier .MSI se instala como SYSTEM. Ejecuta exploit.ps1." -ForegroundColor Red
} else {
    Write-Host "[OK] No explotable: se requiere AlwaysInstallElevated=1 en HKLM y HKCU a la vez." -ForegroundColor Green
}

Write-Host "`n[i] Equivalente:  winPEAS / PrivescCheck (lo marcan en rojo)." -ForegroundColor Yellow
Write-Host "[i] Manual:  reg query HKLM\$path /v AlwaysInstallElevated  +  reg query HKCU\$path /v AlwaysInstallElevated" -ForegroundColor Yellow
