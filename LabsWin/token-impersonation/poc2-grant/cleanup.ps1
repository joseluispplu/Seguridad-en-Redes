#requires -RunAsAdministrator
# === PoC2: revocar SeImpersonate y dejar la VM como estaba ===
$ErrorActionPreference = 'SilentlyContinue'

# Revocar el privilegio quitando el SID de lowpriv de las lineas de USER_RIGHTS
$sid = (New-Object Security.Principal.NTAccount('lowpriv')).Translate([Security.Principal.SecurityIdentifier]).Value 2>$null
if ($sid) {
    $cfg = Join-Path $env:TEMP 'secpol.cfg'; $sdb = Join-Path $env:TEMP 'secpol.sdb'
    secedit /export /cfg $cfg /areas USER_RIGHTS | Out-Null
    $tag = "*$sid"
    $lines = Get-Content $cfg | ForEach-Object {
        if ($_ -match '^\s*Se(Impersonate|AssignPrimaryToken)Privilege\s*=') {
            ($_ -split '=',2)[0].TrimEnd() + ' = ' + ((($_ -split '=',2)[1] -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ -and $_ -ne $tag }) -join ',')
        } else { $_ }
    }
    Set-Content -Path $cfg -Value $lines -Encoding Unicode
    secedit /import /db $sdb /cfg $cfg /areas USER_RIGHTS | Out-Null
    secedit /configure /db $sdb /areas USER_RIGHTS | Out-Null
    gpupdate /target:computer /force | Out-Null
    Remove-Item $cfg,$sdb -Force -ErrorAction SilentlyContinue
}

# Restaurar Spooler y borrar usuarios
Set-Service -Name Spooler -StartupType Automatic; Start-Service -Name Spooler -ErrorAction SilentlyContinue
net user pwned   /delete 2>$null
net user lowpriv /delete 2>$null
Write-Host "[+] PoC2 limpiada (privilegio revocado, Spooler restaurado, usuarios borrados)." -ForegroundColor Green
