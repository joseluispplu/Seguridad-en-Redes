# === PoC3: ¿hay tareas que resuelven su binario por una ruta de busqueda ESCRIBIBLE? ===
# Ejecutar como el usuario SIN privilegios.
$ErrorActionPreference = 'SilentlyContinue'
$me = "$env:USERDOMAIN\$env:USERNAME"

function Test-WritableDir($p) {
    if (-not $p -or -not (Test-Path $p)) { return $false }
    try {
        $acl = Get-Acl $p
        $ids = @($me, 'BUILTIN\Usuarios','BUILTIN\Users','NT AUTHORITY\Authenticated Users','Todos','Everyone')
        foreach ($ace in $acl.Access) {
            if ($ace.AccessControlType -eq 'Allow' -and ($ace.IdentityReference.Value -in $ids) -and
                ($ace.FileSystemRights -match 'Write|Modify|FullControl|CreateFiles')) { return $true }
        }
    } catch {}
    return $false
}

Write-Host "[*] Directorios del PATH del sistema que son ESCRIBIBLES (hijack por ruta de busqueda):" -ForegroundColor Cyan
$sysPath = [Environment]::GetEnvironmentVariable('Path','Machine') -split ';' | Where-Object { $_ }
foreach ($d in $sysPath) {
    if (Test-WritableDir $d) { Write-Host "[ESCRIBIBLE] $d" -ForegroundColor Red }
}

Write-Host "`n[*] Tareas privilegiadas con accion por NOMBRE (sin ruta completa) y/o 'Start in' escribible:" -ForegroundColor Cyan
Get-ScheduledTask | Where-Object { $_.Principal.UserId -match 'SYSTEM|Administrador|Administrator' -or $_.Principal.RunLevel -eq 'Highest' } | ForEach-Object {
    foreach ($a in ($_.Actions | Where-Object { $_.Execute })) {
        $wd = $a.WorkingDirectory
        $bare = ($a.Arguments -match '(^|\s)([^\\\s"]+\.(exe|bat|cmd|ps1))(\s|$)')
        if (($wd -and (Test-WritableDir $wd)) -or $bare) {
            Write-Host "[REVISAR] Tarea '$($_.TaskName)' (como $($_.Principal.UserId)) accion='$($a.Execute) $($a.Arguments)' StartIn='$wd'" -ForegroundColor Yellow
        }
    }
}

Write-Host "`n[i] Concepto hermano: Unquoted Service Path / Scheduled task con image path sin comillas (PrivescCheck lo marca)." -ForegroundColor Yellow
Write-Host "[i] Si ves un directorio [ESCRIBIBLE] en la ruta de busqueda de una tarea SYSTEM -> exploit.ps1." -ForegroundColor Yellow
