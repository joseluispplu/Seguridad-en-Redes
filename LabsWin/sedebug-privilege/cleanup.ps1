#requires -RunAsAdministrator
# === LAB: deja la VM como estaba ===
$ErrorActionPreference = 'SilentlyContinue'
$sid = (New-Object System.Security.Principal.NTAccount('lowpriv')).Translate(
        [System.Security.Principal.SecurityIdentifier]).Value
$cfg = Join-Path $env:TEMP 'secpol_clean.cfg'
secedit /export /cfg $cfg /areas USER_RIGHTS | Out-Null
$lines = Get-Content $cfg
$lines = $lines -replace [regex]::Escape(",*$sid"),'' -replace [regex]::Escape("*$sid,"),'' -replace [regex]::Escape("*$sid"),''
Set-Content -Path $cfg -Value $lines -Encoding Unicode
secedit /configure /db "$env:WINDIR\security\local.sdb" /cfg $cfg /areas USER_RIGHTS | Out-Null
Remove-Item $cfg -Force

Remove-Item 'C:\Users\Public\lsass.dmp' -Force
net user lowpriv /delete 2>$null
Write-Host "[+] Laboratorio limpiado (SeDebugPrivilege revocado, dump y usuario borrados)." -ForegroundColor Green
