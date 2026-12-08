#requires -RunAsAdministrator
# === LAB scheduled-task · PoC2: tarea (SYSTEM) con la DACL del OBJETO modificable por usuarios ===
# Ejecutar COMO ADMINISTRADOR en una VM de laboratorio aislada. Solo educativo.
# Aqui la vuln NO es un script (la accion es un comando fijo no escribible): es que la DACL del
# objeto tarea permite a un usuario normal CAMBIAR su accion (schtasks /change) -> corre como SYSTEM.
$ErrorActionPreference = 'Stop'
$task2 = 'LabMaintenance2'

# 1. Tarea SYSTEM con una accion benigna fija
schtasks /create /tn $task2 /tr "cmd /c echo mantenimiento2" /sc minute /mo 1 /ru SYSTEM /rl HIGHEST /f | Out-Null

# 2. LA MALA CONFIG: DACL del objeto tarea con escritura para 'Authenticated Users' (COM + SDDL)
$svc = New-Object -ComObject Schedule.Service; $svc.Connect()
$root = $svc.GetFolder('\')
$def  = $root.GetTask("\$task2").Definition
$sddl = 'D:(A;;FA;;;BA)(A;;FA;;;SY)(A;;FRFWFX;;;AU)'   # AU = Authenticated Users: read+write+execute
$root.RegisterTaskDefinition("\$task2", $def, 4, 'S-1-5-18', $null, 5, $sddl) | Out-Null   # 4 = UPDATE

# 3. Usuario sin privilegios
net user lowpriv 'Lab12345!' /add 2>$null

Write-Host "`n[+] Tarea '$task2' (SYSTEM) con DACL modificable por Authenticated Users." -ForegroundColor Green
Write-Host "[i] Inicia sesion como 'lowpriv' (Lab12345!) y ejecuta enumerate.ps1 / exploit.ps1." -ForegroundColor Yellow
