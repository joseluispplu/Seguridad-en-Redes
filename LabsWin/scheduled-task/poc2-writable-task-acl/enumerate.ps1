# === PoC2: ¿hay tareas privilegiadas cuya DEFINICION puedo MODIFICAR? ===
# Ejecutar como el usuario SIN privilegios. Proxy: ACL del fichero de la tarea en System32\Tasks.
$ErrorActionPreference = 'SilentlyContinue'
$me = "$env:USERDOMAIN\$env:USERNAME"
Write-Host "[*] Buscando tareas privilegiadas con definicion modificable (usuario: $me)...`n" -ForegroundColor Cyan

function Test-Writable($path) {
    if (-not (Test-Path $path)) { return $false }
    try {
        $acl = Get-Acl $path
        $ids = @($me, 'BUILTIN\Usuarios','BUILTIN\Users','NT AUTHORITY\Authenticated Users','Todos','Everyone')
        foreach ($ace in $acl.Access) {
            if ($ace.AccessControlType -eq 'Allow' -and ($ace.IdentityReference.Value -in $ids) -and
                ($ace.FileSystemRights -match 'Write|Modify|FullControl')) { return $true }
        }
    } catch {}
    return $false
}

$found = $false
Get-ScheduledTask | Where-Object { $_.Principal.UserId -match 'SYSTEM|Administrador|Administrator' -or $_.Principal.RunLevel -eq 'Highest' } | ForEach-Object {
    $f = Join-Path "$env:SystemRoot\System32\Tasks" ($_.TaskPath.TrimStart('\') + $_.TaskName)
    if (Test-Writable $f) {
        Write-Host "[VULNERABLE] Puedo MODIFICAR la tarea '$($_.TaskName)' (como $($_.Principal.UserId)) -> schtasks /change /tr" -ForegroundColor Red
        $found = $true
    }
}
if (-not $found) { Write-Host "[OK] Ninguna tarea privilegiada con definicion modificable." -ForegroundColor Green }

Write-Host "`n[i] Comprobacion del descriptor de seguridad de una tarea:  schtasks /query /tn <tarea> /v /fo LIST  +  (DACL en System32\Tasks o registro)." -ForegroundColor Yellow
Write-Host "[i] PrivescCheck marca tareas con DACL modificable. Si sale [VULNERABLE], ejecuta exploit.ps1." -ForegroundColor Yellow
