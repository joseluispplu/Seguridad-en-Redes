#requires -RunAsAdministrator
# === LAB: servicio con DACL DEBIL (Weak Service Permissions) ===
# Ejecutar COMO ADMINISTRADOR en una VM de laboratorio aislada.
# Aqui la vuln es el SECURITY DESCRIPTOR del servicio: un usuario normal
# obtiene SERVICE_CHANGE_CONFIG y puede reescribir el binPath.
$ErrorActionPreference = 'Stop'

$svcName = 'WeakSvc'

# 1. Crear un servicio benigno (binPath bien entrecomillado: la ruta NO es el problema)
sc.exe create $svcName binPath= "C:\Windows\System32\cmd.exe /c echo lab" start= demand DisplayName= "Weak Permissions Service" | Out-Null

# 2. DEBILITAR la DACL del servicio: 'Authenticated Users' con permisos amplios
#    CC=QueryConfig DC=ChangeConfig LC=QueryStatus SW=EnumDeps RP=Start WP=Stop
#    DT=PauseContinue LO=Interrogate CR=UserDefined RC=ReadControl
#    -> DC + RP + WP es lo que hace falta para explotarlo.
$sd = (sc.exe sdshow $svcName | Where-Object { $_ -match '^D:' })
if (-not $sd) { throw "No pude leer el SD del servicio." }
$newSd = $sd -replace '^(D:[^S]*)', '$1(A;;CCDCLCSWRPWPDTLOCRRC;;;AU)'
sc.exe sdset $svcName "$newSd" | Out-Null

# 3. (OPCIONAL) usuario sin privilegios
net user lowpriv 'Lab12345!' /add 2>$null

Write-Host "`n[+] Servicio '$svcName' creado con DACL debil." -ForegroundColor Green
Write-Host "[+] SD nuevo:" -ForegroundColor Green
sc.exe sdshow $svcName
Write-Host "[i] (Con accesschk veras SERVICE_CHANGE_CONFIG para tu usuario)" -ForegroundColor Yellow
Write-Host "[i] Inicia sesion como 'lowpriv' (Lab12345!) y ejecuta exploit.ps1" -ForegroundColor Yellow
