#requires -RunAsAdministrator
# === PoC1 (Win11): igual que win10 pero con el Spooler DESHABILITADO (hardening) ===
# Resultado didactico: PrintSpoofer fallara (no hay Spooler) -> el alumno usa GodPotato.
$ErrorActionPreference = 'Stop'

# 1. Usuario de practica
net user lowpriv 'Lab12345!' /add 2>$null

# 2. Carpeta de datos del "servicio", ESCRIBIBLE por Users (no el binario)
$dir = 'C:\SvcData'
New-Item -ItemType Directory -Force -Path $dir | Out-Null
Set-Content -Path "$dir\run.bat" -Value "@echo off`r`nrem tarea periodica de la aplicacion (corre como NETWORK SERVICE)`r`n" -Encoding ASCII
icacls $dir /grant "*S-1-5-32-545:(OI)(CI)(M)" | Out-Null   # Users: Modify

# 3. "Servicio/app" como NETWORK SERVICE que ejecuta el .bat cada minuto
schtasks /create /tn VulnAppSvc /tr "cmd /c C:\SvcData\run.bat" /sc minute /mo 1 `
         /ru "NT AUTHORITY\NETWORK SERVICE" /f | Out-Null

# 4. Win11: DESHABILITAR el Spooler (hardening post-PrintNightmare)
Stop-Service -Name Spooler -Force -ErrorAction SilentlyContinue
Set-Service -Name Spooler -StartupType Disabled

Write-Host "`n[+] PoC1 (Win11) lista." -ForegroundColor Green
Write-Host "[i] 'VulnAppSvc' corre como NETWORK SERVICE y ejecuta C:\SvcData\run.bat cada minuto." -ForegroundColor Yellow
Write-Host "[i] Spooler DESHABILITADO -> PrintSpoofer fallara; usa GodPotato (RPC/DCOM)." -ForegroundColor Yellow
Write-Host "[i] Inicia sesion como 'lowpriv' (Lab12345!) y ejecuta enumerate.ps1 / exploit.ps1." -ForegroundColor Yellow
