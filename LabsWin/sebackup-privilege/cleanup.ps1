#requires -RunAsAdministrator
# === LAB: deja la VM como estaba ===
$ErrorActionPreference = 'SilentlyContinue'

# 1. Quitar SeBackupPrivilege a 'lowpriv' (reexportar, eliminar su SID, reimportar)
$sid = (New-Object System.Security.Principal.NTAccount('lowpriv')).Translate(
        [System.Security.Principal.SecurityIdentifier]).Value
$cfg = Join-Path $env:TEMP 'secpol_clean.cfg'
secedit /export /cfg $cfg /areas USER_RIGHTS | Out-Null
$lines = Get-Content $cfg
$lines = $lines -replace [regex]::Escape(",*$sid"),'' -replace [regex]::Escape("*$sid,"),'' -replace [regex]::Escape("*$sid"),''
Set-Content -Path $cfg -Value $lines -Encoding Unicode
secedit /configure /db "$env:WINDIR\security\local.sdb" /cfg $cfg /areas USER_RIGHTS | Out-Null
Remove-Item $cfg -Force

# 2. Borrar hives volcadas y usuario
Remove-Item 'C:\Users\Public\sam.hive','C:\Users\Public\system.hive','C:\Users\Public\security.hive' -Force
net user lowpriv /delete 2>$null

Write-Host "[+] Laboratorio limpiado." -ForegroundColor Green
