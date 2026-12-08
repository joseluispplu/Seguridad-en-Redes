#requires -RunAsAdministrator
# === LAB: deja la VM como estaba ===
$ErrorActionPreference = 'SilentlyContinue'

# 1. Revocar SeLoadDriverPrivilege a lowpriv
$sid = (New-Object System.Security.Principal.NTAccount('lowpriv')).Translate(
        [System.Security.Principal.SecurityIdentifier]).Value
$cfg = Join-Path $env:TEMP 'secpol_clean.cfg'
secedit /export /cfg $cfg /areas USER_RIGHTS | Out-Null
$lines = Get-Content $cfg
$lines = $lines -replace [regex]::Escape(",*$sid"),'' -replace [regex]::Escape("*$sid,"),'' -replace [regex]::Escape("*$sid"),''
Set-Content -Path $cfg -Value $lines -Encoding Unicode
secedit /configure /db "$env:WINDIR\security\local.sdb" /cfg $cfg /areas USER_RIGHTS | Out-Null
Remove-Item $cfg -Force

# 2. Descargar el driver y borrar la clave creada (en el HKCU de lowpriv)
sc.exe stop Capcom 2>$null | Out-Null
sc.exe delete Capcom 2>$null | Out-Null
reg delete "HKU\$sid\System\CurrentControlSet\Capcom" /f 2>$null | Out-Null

net user lowpriv /delete 2>$null
Write-Host "[+] Laboratorio limpiado (privilegio revocado, driver Capcom descargado/borrado, usuario borrado)." -ForegroundColor Green
Write-Host "[i] Si el driver seguia cargado, reinicia la VM para asegurar que sale del kernel." -ForegroundColor Yellow
