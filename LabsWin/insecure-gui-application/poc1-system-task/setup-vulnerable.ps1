#requires -RunAsAdministrator
# === LAB: Insecure GUI Application — PoC1 (GUI como SYSTEM en sesion interactiva) ===
# Ejecutar COMO ADMINISTRADOR en una VM de laboratorio aislada.
# Vector: una tarea programada lanza el visor como NT AUTHORITY\SYSTEM y, con /IT,
# intenta renderizarlo en la sesion del usuario. El breakout dara una shell SYSTEM.
$ErrorActionPreference = 'Stop'

$viewer = (Resolve-Path (Join-Path $PSScriptRoot '..\vuln-viewer.ps1')).Path
$task   = 'LAB_GUI_SystemViewer'

# Usuario sin privilegios para las practicas
net user lowpriv 'Lab12345!' /add 2>$null | Out-Null

# (cmdlets: pasar a schtasks un /tr con comillas dentro lo parte en varios argumentos)
$act = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument "-NoProfile -WindowStyle Normal -ExecutionPolicy Bypass -File `"$viewer`""
$pr  = New-ScheduledTaskPrincipal -UserId 'SYSTEM' -LogonType ServiceAccount -RunLevel Highest
Register-ScheduledTask -TaskName $task -Action $act -Principal $pr -Force | Out-Null

Write-Host "[*] Lanzando el visor como SYSTEM..." -ForegroundColor Cyan
schtasks /run /tn $task | Out-Null

Write-Host "`n[+] Tarea '$task' creada (RU=SYSTEM, /IT, /RL HIGHEST) y ejecutada." -ForegroundColor Green
Write-Host "[i] El titulo del visor debe decir: [corriendo como: nt authority\system]." -ForegroundColor Yellow
Write-Host "[i] Si la ventana NO aparece (session-0 isolation), usa el PLAN B fiable:" -ForegroundColor Yellow
Write-Host "      PsExec64.exe -accepteula -s -i 1 powershell -ExecutionPolicy Bypass -File `"$viewer`"" -ForegroundColor Yellow
Write-Host "[i] Luego, como lowpriv, ejecuta exploit.ps1 (guia de breakout)." -ForegroundColor Yellow
