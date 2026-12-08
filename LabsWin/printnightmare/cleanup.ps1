#requires -RunAsAdministrator
# === LAB: deja la VM como estaba ===
$ErrorActionPreference = 'SilentlyContinue'

# 1. Quitar la mala config Point-and-Print
Remove-Item 'HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\Printers\PointAndPrint' -Recurse -Force

# 2. Reiniciar el Spooler y limpiar drivers maliciosos cargados (se purgan al reiniciar el servicio)
Stop-Service Spooler -Force
Remove-Item "$env:SystemRoot\System32\spool\drivers\x64\3\*evil*","$env:SystemRoot\System32\spool\drivers\x64\3\*nightmare*" -Force -ErrorAction SilentlyContinue
Start-Service Spooler

# 3. Borrar el usuario creado por el exploit y el de practicas
net user pwned   /delete 2>$null
net user lowpriv /delete 2>$null

Write-Host "[+] Laboratorio limpiado (Point-and-Print revertido, Spooler reiniciado, usuarios borrados)." -ForegroundColor Green
