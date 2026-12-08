#requires -RunAsAdministrator
# === LAB: deja la VM como estaba ===
# Restaura la ACL correcta de las hives, borra la shadow copy creada por el lab y los artefactos.
$ErrorActionPreference = 'SilentlyContinue'
$cfg = "$env:SystemRoot\System32\config"

# 1. Quitar la lectura concedida a BUILTIN\Users sobre SAM/SYSTEM/SECURITY (la mala config)
foreach ($h in 'SAM','SYSTEM','SECURITY') {
    icacls "$cfg\$h" /remove:g "*S-1-5-32-545" | Out-Null
}

# 2. Borrar la shadow copy mas reciente (la que creo el setup) — en una VM de lab es segura
$last = Get-CimInstance Win32_ShadowCopy | Sort-Object InstallDate -Descending | Select-Object -First 1
if ($last) { vssadmin delete shadows /shadow=$($last.ID) /quiet 2>$null | Out-Null }

# 3. Borrar las hives copiadas y el usuario de practicas
Remove-Item "$env:TEMP\hivenightmare" -Recurse -Force
net user lowpriv /delete 2>$null

Write-Host "[+] Laboratorio limpiado: ACL de hives restaurada, shadow copy del lab borrada, artefactos eliminados." -ForegroundColor Green
Write-Host "[i] Comprueba que la SAM ya NO da lectura a Users:  icacls $cfg\SAM" -ForegroundColor Yellow
