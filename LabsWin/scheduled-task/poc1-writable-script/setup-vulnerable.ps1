#requires -RunAsAdministrator
# === LAB scheduled-task · PoC1: tarea (SYSTEM) que ejecuta un SCRIPT escribible ===
# Ejecutar COMO ADMINISTRADOR en una VM de laboratorio aislada. Solo educativo.
# La tarea corre como SYSTEM cada minuto y lanza un .bat que un usuario sin privilegios puede MODIFICAR.
$ErrorActionPreference = 'Stop'

$taskName = 'LabMaintenance'
$dir      = 'C:\Scripts'
$bat      = Join-Path $dir 'mantenimiento.bat'

# 1. Carpeta + script de "mantenimiento" legitimo
New-Item -ItemType Directory -Path $dir -Force | Out-Null
Set-Content -Path $bat -Value '@echo off' -Encoding ASCII
Add-Content -Path $bat -Value 'rem tarea de mantenimiento periodica'

# 2. PERMISOS DEBILES: 'Usuarios' puede MODIFICAR el script (y la carpeta)
icacls "$dir" /grant "*S-1-5-32-545:(OI)(CI)(M)" | Out-Null   # *S-1-5-32-545 = BUILTIN\Users

# 3. Tarea que ejecuta el .bat como SYSTEM cada minuto
schtasks /create /tn $taskName /tr "cmd /c $bat" /sc minute /mo 1 /ru SYSTEM /rl HIGHEST /f | Out-Null

# 4. Usuario sin privilegios
net user lowpriv 'Lab12345!' /add 2>$null

Write-Host "`n[+] Tarea '$taskName' (SYSTEM) ejecuta:  $bat" -ForegroundColor Green
Write-Host "[+] Permisos del script (busca Users/Usuarios con (M)/(W)):" -ForegroundColor Green
icacls "$bat"
Write-Host "[i] Inicia sesion como 'lowpriv' (Lab12345!) y ejecuta enumerate.ps1 / exploit.ps1." -ForegroundColor Yellow
