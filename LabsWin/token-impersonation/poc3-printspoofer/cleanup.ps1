#requires -RunAsAdministrator
# === PoC3: revocar SeImpersonate de lowpriv y limpiar ===
$ErrorActionPreference = 'SilentlyContinue'
$sid = (New-Object Security.Principal.NTAccount('lowpriv')).Translate([Security.Principal.SecurityIdentifier]).Value 2>$null
if ($sid) {
    $cfg = Join-Path $env:TEMP 'sp.cfg'; $sdb = Join-Path $env:TEMP 'sp.sdb'; $tag="*$sid"
    secedit /export /cfg $cfg /areas USER_RIGHTS | Out-Null
    $lines = Get-Content $cfg | ForEach-Object {
        if ($_ -match '^\s*SeImpersonatePrivilege\s*=') {
            'SeImpersonatePrivilege = ' + ((($_ -split '=',2)[1] -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ -and $_ -ne $tag }) -join ',')
        } else { $_ }
    }
    Set-Content $cfg $lines -Encoding Unicode
    secedit /import /db $sdb /cfg $cfg /areas USER_RIGHTS | Out-Null
    secedit /configure /db $sdb /areas USER_RIGHTS | Out-Null
    gpupdate /target:computer /force | Out-Null
    Remove-Item $cfg,$sdb -Force -ErrorAction SilentlyContinue
}
net user pwned   /delete 2>$null
net user lowpriv /delete 2>$null
Remove-Item 'C:\Windows\Temp\sys.txt' -Force -ErrorAction SilentlyContinue
Write-Host "[+] PoC3 limpiada (SeImpersonate revocado, usuarios borrados)." -ForegroundColor Green
