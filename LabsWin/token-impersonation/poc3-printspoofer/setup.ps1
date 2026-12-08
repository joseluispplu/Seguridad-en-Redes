#requires -RunAsAdministrator
# === PoC3 (PrintSpoofer): contexto con SeImpersonate + Spooler ACTIVO ===
# VM aislada. Solo educativo. PrintSpoofer abusa del servicio Print Spooler para
# coaccionar a SYSTEM a conectarse a un named pipe y robar su token (necesita SeImpersonate).
$ErrorActionPreference = 'Stop'

net user lowpriv 'Lab12345!' /add 2>$null
$sid = (New-Object Security.Principal.NTAccount('lowpriv')).Translate([Security.Principal.SecurityIdentifier]).Value

# Conceder SeImpersonate a lowpriv (simula el foothold de cuenta de servicio)
$cfg = Join-Path $env:TEMP 'sp.cfg'; $sdb = Join-Path $env:TEMP 'sp.sdb'
secedit /export /cfg $cfg /areas USER_RIGHTS | Out-Null
$tag="*$sid"; $lines=Get-Content $cfg; $out=@(); $hit=$false
foreach($l in $lines){
    if($l -match '^\s*SeImpersonatePrivilege\s*='){ $hit=$true; if($l -notmatch [regex]::Escape($tag)){ $l=$l.TrimEnd()+",$tag" } }
    $out+=$l
}
if(-not $hit){ $o2=@(); foreach($l in $out){ $o2+=$l; if($l -match '\[Privilege Rights\]'){ $o2+="SeImpersonatePrivilege = $tag" } }; $out=$o2 }
Set-Content $cfg $out -Encoding Unicode
secedit /import /db $sdb /cfg $cfg /areas USER_RIGHTS | Out-Null
secedit /configure /db $sdb /areas USER_RIGHTS | Out-Null
gpupdate /target:computer /force | Out-Null
Remove-Item $cfg,$sdb -Force -ErrorAction SilentlyContinue

# UAC FILTRA este privilegio en un inicio de sesion INTERACTIVO (token filtrado, como a un admin):
# en la consola whoami /priv no lo mostraria. Se ve entrando por RED: WinRM.
Enable-PSRemoting -Force -SkipNetworkProfileCheck | Out-Null
Add-LocalGroupMember -SID 'S-1-5-32-580' -Member lowpriv -ErrorAction SilentlyContinue   # Usuarios de administracion remota

# PrintSpoofer REQUIERE el Spooler activo
Set-Service -Name Spooler -StartupType Automatic; Start-Service -Name Spooler

Write-Host "`n[+] PoC3 lista: 'lowpriv' con SeImpersonate y Spooler ACTIVO (PrintSpoofer viable)." -ForegroundColor Green
Write-Host "[i] Entra como 'lowpriv' por WinRM (UAC filtra SeImpersonate en consola), descarga PrintSpoofer.exe y ejecuta exploit-printspoofer.ps1." -ForegroundColor Yellow
