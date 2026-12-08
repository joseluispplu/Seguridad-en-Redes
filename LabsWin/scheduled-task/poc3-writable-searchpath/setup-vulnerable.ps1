#requires -RunAsAdministrator
# === LAB scheduled-task · PoC3: ruta de busqueda / "Start in" escribible (unquoted) ===
# Ejecutar COMO ADMINISTRADOR en una VM de laboratorio aislada. Solo educativo.
# La tarea (SYSTEM) ejecuta 'cmd /c agentcheck.bat' SIN ruta completa, con un directorio de trabajo
# (Start in) que un usuario normal puede ESCRIBIR. cmd resuelve 'agentcheck.bat' buscando primero en
# ese directorio -> si plantas ahi tu agentcheck.bat, corre como SYSTEM (hijack por ruta de busqueda).
# Es el primo, para tareas, de Unquoted Service Path: la resolucion del nombre es ambigua/escribible.
$ErrorActionPreference = 'Stop'
$task3 = 'LabMaintenance3'
$dir   = 'C:\LabBin'

# 1. Directorio de trabajo ESCRIBIBLE por usuarios (la mala config)
New-Item -ItemType Directory -Force -Path $dir | Out-Null
icacls $dir /grant "*S-1-5-32-545:(OI)(CI)(M)" | Out-Null   # *S-1-5-32-545 = BUILTIN\Users

# 2. Tarea SYSTEM: 'cmd /c agentcheck.bat' con WorkingDirectory = $dir (via COM, schtasks no fija 'Start in')
$svc = New-Object -ComObject Schedule.Service; $svc.Connect()
$root = $svc.GetFolder('\')
$td = $svc.NewTask(0)
$td.Principal.UserId = 'S-1-5-18'; $td.Principal.LogonType = 5; $td.Principal.RunLevel = 1
$td.Settings.Enabled = $true; $td.Settings.AllowDemandStart = $true
$trg = $td.Triggers.Create(1)                                   # 1 = TASK_TRIGGER_TIME
$trg.StartBoundary = (Get-Date).ToString("yyyy-MM-ddTHH:mm:ss")
$trg.Repetition.Interval = 'PT1M'                                # cada minuto
$act = $td.Actions.Create(0)                                     # 0 = TASK_ACTION_EXEC
$act.Path = 'cmd.exe'
$act.Arguments = '/c agentcheck.bat'                             # nombre SIN ruta -> se resuelve por busqueda
$act.WorkingDirectory = $dir                                     # "Start in" escribible (cmd busca aqui primero)
$root.RegisterTaskDefinition("\$task3", $td, 6, 'S-1-5-18', $null, 5) | Out-Null   # 6 = CREATE_OR_UPDATE

# 3. Usuario sin privilegios
net user lowpriv 'Lab12345!' /add 2>$null

Write-Host "`n[+] Tarea '$task3' (SYSTEM) -> 'cmd /c agentcheck.bat'  (Start in: $dir, escribible por Users)." -ForegroundColor Green
Write-Host "[i] agentcheck.bat NO existe aun: la plantaras tu en exploit.ps1." -ForegroundColor Yellow
Write-Host "[i] Inicia sesion como 'lowpriv' (Lab12345!) y ejecuta enumerate.ps1 / exploit.ps1." -ForegroundColor Yellow
