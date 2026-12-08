# === LAB: comprobar SpoolFool (como 'lowpriv') ===
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "[*] Estado del Print Spooler (debe estar Running):" -ForegroundColor Cyan
Get-Service Spooler | Select-Object Name, Status, StartType | Format-Table -Auto

Write-Host "[*] Carpeta de drivers del spooler (donde se plantara la DLL):" -ForegroundColor Cyan
Write-Host "    $env:SystemRoot\System32\spool\drivers" -ForegroundColor Gray

Write-Host "[i] SpoolFool abusa de SetPrinter (SpoolDirectory arbitrario) -> crea dir como SYSTEM -> DLL hijack." -ForegroundColor Yellow
Write-Host "[i] No hay 'mala config' que mirar: depende del PARCHE (feb-2022). Si el Spooler esta activo -> exploit.ps1." -ForegroundColor Yellow
