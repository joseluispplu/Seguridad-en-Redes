#requires -RunAsAdministrator
# === LAB: tarea de SYSTEM que copia de una carpeta a otra, dentro de una ruta escribible por Usuarios ===
# Ejecutar COMO ADMINISTRADOR en una VM de laboratorio AISLADA. HAZ UNA INSTANTANEA ANTES.
$ErrorActionPreference = 'Stop'

New-Item -ItemType Directory -Force -Path 'C:\Apps\Plantillas','C:\Apps\Destino' | Out-Null
icacls C:\Apps /grant '*S-1-5-32-545:(OI)(CI)(M)' | Out-Null      # BUILTIN\Usuarios: Modificar

# Tarea con cmdlets (sin '\' al final de la ruta: con schtasks, en PowerShell 5.1, '\"' rompe los argumentos)
$act = New-ScheduledTaskAction -Execute 'cmd.exe' -Argument '/c copy /y C:\Apps\Plantillas\* C:\Apps\Destino'
$trg = New-ScheduledTaskTrigger -Once -At (Get-Date) -RepetitionInterval (New-TimeSpan -Minutes 1)
$pr  = New-ScheduledTaskPrincipal -UserId 'SYSTEM' -LogonType ServiceAccount -RunLevel Highest
Register-ScheduledTask -TaskName 'CorpPlantillas' -Action $act -Trigger $trg -Principal $pr -Force | Out-Null

net user lowpriv 'Lab12345!' /add 2>$null | Out-Null

Write-Host "`n[+] Tarea 'CorpPlantillas' (SYSTEM, cada minuto): copy C:\Apps\Plantillas\* -> C:\Apps\Destino" -ForegroundColor Green
Write-Host "[i] Compila wpts.c en Kali, y como 'lowpriv' ejecuta enumerate.ps1 / exploit.ps1." -ForegroundColor Yellow
