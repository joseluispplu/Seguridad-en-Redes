#requires -RunAsAdministrator
# === PoC1: deja la VM como estaba ===
$ErrorActionPreference = 'SilentlyContinue'

schtasks /delete /tn VulnAppSvc /f 2>$null | Out-Null
Remove-Item 'C:\SvcData' -Recurse -Force -ErrorAction SilentlyContinue

# Restaurar el Spooler (win11 lo habia deshabilitado)
Set-Service -Name Spooler -StartupType Automatic -ErrorAction SilentlyContinue
Start-Service -Name Spooler -ErrorAction SilentlyContinue

# Usuarios creados durante la practica
net user pwned   /delete 2>$null
net user lowpriv /delete 2>$null
Remove-Item 'C:\Windows\Temp\tok_proof.txt' -Force -ErrorAction SilentlyContinue

Write-Host "[+] PoC1 limpiada (tarea, carpeta, Spooler restaurado, usuarios)." -ForegroundColor Green
