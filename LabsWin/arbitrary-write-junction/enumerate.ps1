# === LAB: tareas de SYSTEM que escriben en rutas que puedo cambiar (como 'lowpriv') ===
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "[*] Tareas de SYSTEM que copian o mueven ficheros:" -ForegroundColor Cyan
Get-ScheduledTask | Where-Object { $_.Principal.UserId -match 'SYSTEM' } | ForEach-Object {
    foreach ($a in $_.Actions) {
        if ("$($a.Execute) $($a.Arguments)" -match 'copy|move|xcopy|robocopy') {
            Write-Host "    $($_.TaskName): $($a.Execute) $($a.Arguments)" -ForegroundColor Red }
    }
}
Write-Host "`n[*] ACL de C:\Apps (busca Usuarios/Users con (M)):" -ForegroundColor Cyan
icacls C:\Apps
Write-Host "[*] Puedo escribir en System32?" -ForegroundColor Cyan
try { Set-Content C:\Windows\System32\lab-prueba.txt 'x' -ErrorAction Stop; Write-Host "    Si (raro)" }
catch { Write-Host "    No: acceso denegado (lo esperado)" }
Write-Host "[i] Si la carpeta destino de una tarea de SYSTEM se puede borrar y sustituir -> exploit.ps1" -ForegroundColor Yellow
