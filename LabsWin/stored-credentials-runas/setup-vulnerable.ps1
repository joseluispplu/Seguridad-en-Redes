#requires -RunAsAdministrator
# === LAB: Stored Credentials (Runas /savecred) ===
# Ejecutar COMO ADMINISTRADOR en una VM de laboratorio AISLADA. Solo educativo.
# Simula que un admin guardo sus credenciales en el Administrador de credenciales DEL usuario
# sin privilegios (p. ej. para automatizar tareas). Un atacante las reutiliza con
# 'runas /savecred' SIN conocer la contrasena.
$ErrorActionPreference = 'Stop'
$PASS = 'Sup3rP@ss123!'

# 1. Cuenta ADMIN cuyas credenciales se guardan, y usuario de practica
net user labadmin $PASS /add 2>$null
net localgroup Administradores labadmin /add 2>$null
net localgroup Administrators  labadmin /add 2>$null
net user lowpriv 'Lab12345!' /add 2>$null

# 2. Sembrar la credencial EN EL VAULT DE 'lowpriv'
#    El Administrador de credenciales es por-usuario, asi que lo hacemos con una tarea
#    programada que corre COMO lowpriv. El target 'Domain:interactive=<EQUIPO>\labadmin'
#    es el que 'runas /savecred /user:<EQUIPO>\labadmin' consulta.
$bat = 'C:\Windows\Temp\seedcred.bat'
@"
@echo off
cmdkey /add:"Domain:interactive=%COMPUTERNAME%\labadmin" /user:"%COMPUTERNAME%\labadmin" /pass:$PASS
"@ | Set-Content -Path $bat -Encoding ASCII

$runAt = (Get-Date).AddMinutes(1).ToString('HH:mm')
schtasks /create /tn SeedCred /tr "cmd /c $bat" /sc once /st $runAt /ru lowpriv /rp 'Lab12345!' /f | Out-Null
schtasks /run /tn SeedCred | Out-Null
Start-Sleep -Seconds 5
schtasks /delete /tn SeedCred /f 2>$null | Out-Null
Remove-Item $bat -Force -ErrorAction SilentlyContinue

Write-Host "`n[+] Credencial de 'labadmin' sembrada en el vault de 'lowpriv'." -ForegroundColor Green
Write-Host "[i] Inicia sesion como 'lowpriv' (Lab12345!) y ejecuta enumerate.ps1 / exploit.ps1." -ForegroundColor Yellow
Write-Host "[!] Si exploit.ps1 pidiera contrasena, la siembra no cuajo: como lowpriv ejecuta una vez:" -ForegroundColor DarkYellow
Write-Host '    cmdkey /add:"Domain:interactive=%COMPUTERNAME%\labadmin" /user:"%COMPUTERNAME%\labadmin" /pass:Sup3rP@ss123!' -ForegroundColor DarkYellow
