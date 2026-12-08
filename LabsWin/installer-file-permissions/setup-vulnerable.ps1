#requires -RunAsAdministrator
# === LAB: Executable Installer File Permissions Weakness (MITRE T1574.005) ===
# Ejecutar COMO ADMINISTRADOR en una VM de laboratorio aislada.
# Un "actualizador" corre como SYSTEM (tarea programada) y su .exe es SOBRESCRIBIBLE
# por un usuario sin privilegios.
$ErrorActionPreference = 'Stop'

$taskName = 'MyUpdater'
$dir      = 'C:\Program Files\MyUpdater'
$exe      = Join-Path $dir 'updater.exe'

# 1. Crear el "actualizador" legitimo (placeholder que solo espera)
New-Item -ItemType Directory -Path $dir -Force | Out-Null
$csSrc = 'class U { static void Main(){ System.Threading.Thread.Sleep(3000); } }'
$csFile = Join-Path $env:TEMP 'updater.cs'
Set-Content -Path $csFile -Value $csSrc -Encoding ASCII
$csc = "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
if (-not (Test-Path $csc)) { $csc = "$env:WINDIR\Microsoft.NET\Framework\v4.0.30319\csc.exe" }
& $csc /nologo /target:exe /out:"$exe" "$csFile" | Out-Null

# 2. PERMISOS DEBILES sobre el .exe: 'Usuarios' puede MODIFICAR/sobrescribir el binario
icacls "$exe" /grant "*S-1-5-32-545:(M)" | Out-Null   # *S-1-5-32-545 = BUILTIN\Users

# 3. Tarea programada que ejecuta el .exe como SYSTEM cada minuto
#    (cmdlets: con schtasks, en PowerShell \" NO escapa la comilla y la ruta con espacios se rompe)
$act = New-ScheduledTaskAction -Execute $exe
$trg = New-ScheduledTaskTrigger -Once -At (Get-Date) -RepetitionInterval (New-TimeSpan -Minutes 1)
$pr  = New-ScheduledTaskPrincipal -UserId 'SYSTEM' -LogonType ServiceAccount -RunLevel Highest
Register-ScheduledTask -TaskName $taskName -Action $act -Trigger $trg -Principal $pr -Force | Out-Null

# 4. (OPCIONAL) usuario sin privilegios
net user lowpriv 'Lab12345!' /add 2>$null

Write-Host "`n[+] Tarea '$taskName' (SYSTEM) ejecuta:  $exe" -ForegroundColor Green
Write-Host "[+] Permisos del .exe (busca Users/Usuarios con (M)/(W)):" -ForegroundColor Green
icacls "$exe"
Write-Host "[i] Inicia sesion como 'lowpriv' (Lab12345!) y ejecuta exploit.ps1" -ForegroundColor Yellow
