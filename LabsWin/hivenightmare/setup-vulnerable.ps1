#requires -RunAsAdministrator
# === LAB: HiveNightmare / SeriousSAM (CVE-2021-36934) ===
# Ejecutar COMO ADMINISTRADOR en una VM de laboratorio aislada.
# La vuln: ACL demasiado permisiva sobre las hives SAM/SYSTEM/SECURITY en config\,
# que las hace LEGIBLES por usuarios normales. Los ficheros vivos estan BLOQUEADOS,
# pero las INSTANTANEAS (VSS) contienen copias con esa misma ACL -> un usuario sin
# privilegios lee la SAM de una shadow copy y extrae los hashes de cuentas LOCALES.
# En equipos parcheados (post jul-2021) esto NO es el default: el setup lo RECREA.
$ErrorActionPreference = 'Stop'
$cfg   = "$env:SystemRoot\System32\config"
$hives = 'SAM','SYSTEM','SECURITY'

# 1. RECREAR la mala config: conceder a BUILTIN\Users (S-1-5-32-545) lectura sobre las hives.
#    Se puede cambiar la DACL aunque el fichero este en uso (no requiere acceso exclusivo).
foreach ($h in $hives) {
    icacls "$cfg\$h" /grant "*S-1-5-32-545:(R)" | Out-Null
}

# 2. Crear una INSTANTANEA (shadow copy) que CAPTURE esa ACL permisiva.
#    En Win10/11 cliente 'vssadmin create' no existe; usamos el metodo WMI.
$r = (Get-WmiObject -List Win32_ShadowCopy).Create("$env:SystemDrive\", "ClientAccessible")

# 3. Usuario sin privilegios para las practicas
net user lowpriv 'Lab12345!' /add 2>$null | Out-Null

Write-Host "`n[+] Mala config aplicada: BUILTIN\Users con LECTURA sobre SAM/SYSTEM/SECURITY." -ForegroundColor Green
Write-Host "[+] Instantanea VSS creada (ReturnValue=$($r.ReturnValue), ShadowID=$($r.ShadowID))." -ForegroundColor Green
Write-Host "[+] ACL actual de la SAM:" -ForegroundColor Green
icacls "$cfg\SAM"
Write-Host "[i] Inicia sesion como 'lowpriv' (Lab12345!) y ejecuta enumerate.ps1 / exploit.ps1." -ForegroundColor Yellow
