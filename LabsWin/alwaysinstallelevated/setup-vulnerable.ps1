#requires -RunAsAdministrator
# === LAB: AlwaysInstallElevated ===
# Ejecutar COMO ADMINISTRADOR en una VM de laboratorio aislada.
# La politica AlwaysInstallElevated (en HKLM **y** HKCU) hace que cualquier
# usuario pueda instalar paquetes .MSI con privilegios de SYSTEM.
$ErrorActionPreference = 'Stop'

# 1. Usuario sin privilegios de practica
net user lowpriv 'Lab12345!' /add 2>$null

# 2. Activar la politica en las DOS ramas (debe estar a 1 en ambas para ser explotable)
New-Item -Path 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Installer' -Force | Out-Null
New-ItemProperty -Path 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Installer' -Name AlwaysInstallElevated -Value 1 -PropertyType DWord -Force | Out-Null

# HKCU del usuario lowpriv: cargamos su hive y escribimos la clave
$sid = (New-Object System.Security.Principal.NTAccount('lowpriv')).Translate(
        [System.Security.Principal.SecurityIdentifier]).Value
reg load "HKU\LAB" "C:\Users\lowpriv\NTUSER.DAT" 2>$null | Out-Null
if ($LASTEXITCODE -eq 0) {
    reg add "HKU\LAB\SOFTWARE\Policies\Microsoft\Windows\Installer" /v AlwaysInstallElevated /t REG_DWORD /d 1 /f | Out-Null
    reg unload "HKU\LAB" | Out-Null
} else {
    Write-Host "[!] No pude cargar el hive de lowpriv (inicia sesion una vez con ese usuario)." -ForegroundColor Yellow
    Write-Host "    Alternativa: como lowpriv, ejecuta:" -ForegroundColor Yellow
    Write-Host '    reg add "HKCU\SOFTWARE\Policies\Microsoft\Windows\Installer" /v AlwaysInstallElevated /t REG_DWORD /d 1 /f' -ForegroundColor Yellow
}

Write-Host "`n[+] AlwaysInstallElevated activado (HKLM + HKCU de lowpriv)." -ForegroundColor Green
Write-Host "[+] Comprobacion:" -ForegroundColor Green
reg query HKLM\Software\Policies\Microsoft\Windows\Installer /v AlwaysInstallElevated
Write-Host "[i] Inicia sesion como 'lowpriv' (Lab12345!) y ejecuta exploit.ps1" -ForegroundColor Yellow
