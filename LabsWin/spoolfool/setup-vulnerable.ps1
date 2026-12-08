#requires -RunAsAdministrator
# === LAB: SpoolFool (CVE-2022-21999) ===
# Ejecutar COMO ADMINISTRADOR en una VM de laboratorio aislada. Solo educativo.
# Vuln: el Print Spooler permite fijar el 'SpoolDirectory' de una impresora a una RUTA ARBITRARIA
# (SetPrinter nivel 2) sin validarla -> creacion de directorio arbitrario COMO SYSTEM -> plantar una
# DLL en una ruta que el spooler carga -> SYSTEM. Es DISTINTA de PrintNightmare (parche feb-2022).
# Precondicion: Spooler activo y sistema sin el parche de feb-2022 (no se "recrea": se asume).
$ErrorActionPreference = 'Stop'

Set-Service -Name Spooler -StartupType Automatic
Start-Service -Name Spooler -ErrorAction SilentlyContinue

net user lowpriv 'Lab12345!' /add 2>$null | Out-Null

Write-Host "`n[+] Print Spooler ACTIVO. lowpriv / Lab12345! creado." -ForegroundColor Green
Get-Service Spooler | Select-Object Name, Status, StartType | Format-Table -Auto
Write-Host "[i] PRECONDICION: sistema SIN el parche de febrero-2022 (CVE-2022-21999)." -ForegroundColor Yellow
Write-Host "[i] Como lowpriv: enumerate.ps1 y exploit.ps1 (SpoolFool.exe)." -ForegroundColor Yellow
