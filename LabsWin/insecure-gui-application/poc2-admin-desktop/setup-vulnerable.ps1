#requires -RunAsAdministrator
# === LAB: Insecure GUI Application — PoC2 (app admin ya en el escritorio) ===
# Ejecutar COMO ADMINISTRADOR en una VM de laboratorio aislada.
# Precondicion REAL de la tecnica: un proceso GUI privilegiado dejado corriendo
# en el escritorio compartido. El setup lo SIMULA lanzando el visor ELEVADO
# (High IL, contexto del admin actual) y dejandolo abierto. No es un bug del
# visor: lo inseguro es dejarlo accesible a un usuario sin privilegios.
$ErrorActionPreference = 'Stop'

$viewer = (Resolve-Path (Join-Path $PSScriptRoot '..\vuln-viewer.ps1')).Path

# Usuario sin privilegios para las practicas
net user lowpriv 'Lab12345!' /add 2>$null | Out-Null

# Lanzar el visor en contexto ELEVADO (el de este admin) y dejarlo abierto en el escritorio
Start-Process powershell.exe -ArgumentList @(
    '-NoProfile', '-WindowStyle', 'Normal', '-ExecutionPolicy', 'Bypass', '-File', "`"$viewer`""
)

Write-Host "`n[+] 'Visor de logs corporativo' lanzado ELEVADO y abierto en el escritorio." -ForegroundColor Green
Write-Host "[i] Esa ventana corre con privilegios de administrador (High IL)." -ForegroundColor Yellow
Write-Host "[i] El titulo muestra el contexto: [corriendo como: <equipo>\Administrador]." -ForegroundColor Yellow
Write-Host "[i] Como usuario sin privilegios, ejecuta exploit.ps1 (guia de breakout)." -ForegroundColor Yellow
