#requires -RunAsAdministrator
# === LAB: deja la VM como estaba ===
$ErrorActionPreference = 'SilentlyContinue'

# 1. Reiniciar el Spooler (purga drivers/DLL cargados) y borrar impresoras 'fool' creadas por la tool
Stop-Service Spooler -Force
Get-Printer | Where-Object { $_.Name -match 'spoolfool|fool|Microsoft XPS.*lab' } | Remove-Printer -EA SilentlyContinue
Remove-Item "$env:SystemRoot\System32\spool\drivers\x64\4\*spoolfool*" -Recurse -Force -EA SilentlyContinue
Start-Service Spooler

# 2. Deshacer el resultado del payload de ejemplo y borrar usuario de practicas
net localgroup administradores lowpriv /delete 2>$null
net localgroup Administrators  lowpriv /delete 2>$null
net user lowpriv /delete 2>$null

Write-Host "[+] Laboratorio limpiado (Spooler reiniciado, impresora/DLL del exploit borradas, usuario borrado)." -ForegroundColor Green
Write-Host "[i] Si SpoolFool creo directorios bajo C:\Windows\System32\spool, revisalos y borralos manualmente." -ForegroundColor Yellow
