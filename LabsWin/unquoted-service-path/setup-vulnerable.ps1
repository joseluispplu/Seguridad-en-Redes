#requires -RunAsAdministrator
# === LAB: crea un servicio vulnerable a Unquoted Service Path ===
# Ejecutar COMO ADMINISTRADOR en una VM de laboratorio aislada.
$ErrorActionPreference = 'Stop'

$svcName = 'UnquotedSvc'
$base    = 'C:\Program Files\Unquoted Path Service'
$realDir = Join-Path $base 'Common Files'
$realBin = Join-Path $realDir 'service.exe'

# 1. Estructura de carpetas (con ESPACIOS en la ruta)
New-Item -ItemType Directory -Path $realDir -Force | Out-Null

# 2. Binario "legitimo" de relleno (placeholder). Vale cualquiera.
Copy-Item 'C:\Windows\System32\cmd.exe' $realBin -Force

# 3. Crear el servicio con binPath SIN COMILLAS  (clave de la vuln)
#    OJO: el espacio tras 'binPath=' es obligatorio en sc.exe
sc.exe create $svcName binPath= "$realBin" start= auto | Out-Null

# 4. Debilitar permisos de la carpeta intermedia: que 'Usuarios' pueda ESCRIBIR
#    (OI)(CI) = hereda a archivos y subcarpetas ; M = Modify
icacls "$base" /grant "*S-1-5-32-545:(OI)(CI)(M)" | Out-Null   # *S-1-5-32-545 = BUILTIN\Users (independiente del idioma)

# 5. (OPCIONAL) Permitir que un usuario normal pueda ARRANCAR/PARAR el servicio
#    asi no hace falta reiniciar la VM para disparar el exploit.
#    Toma el SD actual y le anade (A;;RPWP;;;AU) = start+stop a 'Authenticated Users'.
$sd = (sc.exe sdshow $svcName | Where-Object { $_ -match '^D:' })
if ($sd) {
    $newSd = $sd -replace '^(D:[^S]*)', '$1(A;;RPWP;;;AU)'
    sc.exe sdset $svcName "$newSd" | Out-Null
}

# 6. (OPCIONAL) Usuario sin privilegios para practicar
net user lowpriv 'Lab12345!' /add 2>$null
# (no se anade a ningun grupo de administradores: es un usuario normal)

Write-Host "`n[+] Servicio vulnerable '$svcName' creado." -ForegroundColor Green
sc.exe qc $svcName
Write-Host "`n[+] Permisos de la carpeta:" -ForegroundColor Green
icacls "$base"
Write-Host "`n[i] Inicia sesion como 'lowpriv' (Lab12345!) y ejecuta exploit.ps1" -ForegroundColor Yellow
