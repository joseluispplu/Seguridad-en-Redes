#requires -RunAsAdministrator
# === LAB: Insecure GUI Application — PoC3 (helper privilegiado que lowpriv dispara) ===
# Ejecutar COMO ADMINISTRADOR en una VM de laboratorio aislada.
# Vector: una tarea corre el visor como SYSTEM y su DACL permite que CUALQUIER
# usuario (Authenticated Users) la ARRANQUE bajo demanda. 'lowpriv' la dispara y,
# desde el OpenFileDialog del visor SYSTEM, hace breakout -> shell SYSTEM.
# Se usa el COM de Programador de tareas para poder fijar la DACL (SDDL) permisiva.
$ErrorActionPreference = 'Stop'

$viewer = (Resolve-Path (Join-Path $PSScriptRoot '..\vuln-viewer.ps1')).Path
$task   = 'LAB_GUI_Helper'

# Usuario sin privilegios para las practicas
net user lowpriv 'Lab12345!' /add 2>$null | Out-Null

$svc = New-Object -ComObject Schedule.Service
$svc.Connect()
$root = $svc.GetFolder('\')

$td = $svc.NewTask(0)
$td.RegistrationInfo.Description = 'LAB - helper GUI privilegiado (Insecure GUI Application)'
$td.Principal.UserId    = 'S-1-5-18'   # NT AUTHORITY\SYSTEM
$td.Principal.LogonType  = 5           # TASK_LOGON_SERVICE_ACCOUNT
$td.Principal.RunLevel   = 1           # TASK_RUNLEVEL_HIGHEST
$td.Settings.AllowDemandStart = $true
$td.Settings.Enabled          = $true
$td.Settings.MultipleInstances = 3     # TASK_INSTANCES_PARALLEL

$act = $td.Actions.Create(0)           # TASK_ACTION_EXEC
$act.Path      = 'powershell.exe'
$act.Arguments = "-NoProfile -WindowStyle Normal -ExecutionPolicy Bypass -File `"$viewer`""

# DACL permisiva (la MISCONFIGURACION): Admin/SYSTEM control total; 'Authenticated Users'
# obtiene LECTURA + EJECUCION (FRFX) -> puede ARRANCAR la tarea bajo demanda.
$sddl = 'D:(A;;FA;;;BA)(A;;FA;;;SY)(A;;FRFX;;;AU)'

# RegisterTaskDefinition(Path, Definicion, Flags=CREATE_OR_UPDATE(6), User, Pwd, LogonType=5, SDDL)
$root.RegisterTaskDefinition($task, $td, 6, 'S-1-5-18', $null, 5, $sddl) | Out-Null

Write-Host "`n[+] Tarea '$task' creada: corre como SYSTEM y 'Authenticated Users' puede ARRANCARLA." -ForegroundColor Green
Write-Host "[+] DACL aplicada (SDDL):" -ForegroundColor Green
Write-Host "      $sddl"
Write-Host "[i] Inicia sesion como 'lowpriv' (Lab12345!) y ejecuta exploit.ps1." -ForegroundColor Yellow
Write-Host "[i] Nota: el visor SYSTEM puede no ser visible por session-0 (ver README)." -ForegroundColor Yellow
