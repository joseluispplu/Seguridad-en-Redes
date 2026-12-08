# === PoC1: ¿hay tareas privilegiadas con ACCION (script/exe) escribible? ===
# Ejecutar como el usuario SIN privilegios.
$ErrorActionPreference = 'SilentlyContinue'
$me = "$env:USERDOMAIN\$env:USERNAME"
Write-Host "[*] Buscando tareas privilegiadas con accion escribible (usuario: $me)...`n" -ForegroundColor Cyan

function Test-Writable($path) {
    if (-not $path) { return $false }
    $p = $path.Trim('"')
    if (-not (Test-Path $p)) { $p = Split-Path $p -Parent }     # si el fichero no existe, miro la carpeta
    if (-not (Test-Path $p)) { return $false }
    try {
        $acl = Get-Acl $p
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
    foreach ($a in ($_.Actions | Where-Object { $_.Execute })) {
        $cands = @($a.Execute) + ($a.Arguments -split '\s+' | Where-Object { $_ -match '\.(exe|bat|ps1|cmd|vbs)$' -or $_ -match ':\\' })
        foreach ($c in $cands) {
            if (Test-Writable $c) {
                Write-Host "[VULNERABLE] Tarea '$($_.TaskName)' (como $($_.Principal.UserId)) usa '$c' (escribible)" -ForegroundColor Red
                $found = $true
            }
        }
    }
}
if (-not $found) { Write-Host "[OK] No hay tareas privilegiadas con accion escribible." -ForegroundColor Green }

Write-Host "`n[i] Automatico: winPEAS ('Scheduled Applications') / PrivescCheck. Manual: schtasks /query /fo LIST /v + icacls <script>." -ForegroundColor Yellow
Write-Host "[i] Si sale [VULNERABLE], ejecuta exploit.ps1." -ForegroundColor Yellow
