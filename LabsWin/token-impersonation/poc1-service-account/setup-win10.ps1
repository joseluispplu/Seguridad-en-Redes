#requires -RunAsAdministrator
# === PoC1 (Win10): servicio como NETWORK SERVICE + script de datos escribible ===
# VM de laboratorio AISLADA. Solo educativo.
# Crea el punto de partida realista: una "app/servicio" que corre como NETWORK SERVICE
# (cuenta con SeImpersonate por defecto) y ejecuta cada minuto un .bat de DATOS que un
# usuario sin privilegios puede MODIFICAR (no el binario) -> inyeccion -> shell NETWORK SERVICE.
$ErrorActionPreference = 'Stop'

# 1. Usuario de practica
net user lowpriv 'Lab12345!' /add 2>$null

# 2. Carpeta de datos del "servicio", ESCRIBIBLE por Users (no el binario)
$dir = 'C:\SvcData'
New-Item -ItemType Directory -Force -Path $dir | Out-Null
Set-Content -Path "$dir\run.bat" -Value "@echo off`r`nrem tarea periodica de la aplicacion (corre como NETWORK SERVICE)`r`n" -Encoding ASCII
icacls $dir /grant "*S-1-5-32-545:(OI)(CI)(M)" | Out-Null   # Users: Modify

# 3. "Servicio/app" como NETWORK SERVICE que ejecuta el .bat cada minuto
#    (tarea programada como NETWORK SERVICE: forma fiable de ejecucion periodica
#     bajo una cuenta de servicio; emula la ejecucion de IIS/MSSQL)
schtasks /create /tn VulnAppSvc /tr "cmd /c C:\SvcData\run.bat" /sc minute /mo 1 `
         /ru "NT AUTHORITY\NETWORK SERVICE" /f | Out-Null

# 4. Win10: dejar el Spooler ACTIVO -> PrintSpoofer funcionara
Set-Service -Name Spooler -StartupType Automatic
Start-Service -Name Spooler -ErrorAction SilentlyContinue

Write-Host "`n[+] PoC1 (Win10) lista." -ForegroundColor Green
Write-Host "[i] 'VulnAppSvc' corre como NETWORK SERVICE y ejecuta C:\SvcData\run.bat cada minuto." -ForegroundColor Yellow
Write-Host "[i] C:\SvcData es escribible por Users. Spooler ACTIVO -> usa PrintSpoofer." -ForegroundColor Yellow
Write-Host "[i] Inicia sesion como 'lowpriv' (Lab12345!) y ejecuta enumerate.ps1 / exploit.ps1." -ForegroundColor Yellow
