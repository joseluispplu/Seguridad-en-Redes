#requires -RunAsAdministrator
# === PoC2 (Win11): igual que win10 pero con el Spooler DESHABILITADO -> usar GodPotato ===
$ErrorActionPreference = 'Stop'

net user lowpriv 'Lab12345!' /add 2>$null
$sid = (New-Object Security.Principal.NTAccount('lowpriv')).Translate([Security.Principal.SecurityIdentifier]).Value

$cfg = Join-Path $env:TEMP 'secpol.cfg'; $sdb = Join-Path $env:TEMP 'secpol.sdb'
secedit /export /cfg $cfg /areas USER_RIGHTS | Out-Null
$lines = Get-Content $cfg
function Grant([string[]]$lines,[string]$right,[string]$sid){
    $tag = "*$sid"; $hit=$false; $out=@()
    foreach($l in $lines){
        if($l -match "^\s*$right\s*="){ $hit=$true; if($l -notmatch [regex]::Escape($tag)){ $l = $l.TrimEnd() + ",$tag" } }
        $out += $l
    }
    if(-not $hit){ $out2=@(); foreach($l in $out){ $out2+=$l; if($l -match '\[Privilege Rights\]'){ $out2 += "$right = $tag" } }; $out=$out2 }
    return ,$out
}
$lines = Grant $lines 'SeImpersonatePrivilege'        $sid
$lines = Grant $lines 'SeAssignPrimaryTokenPrivilege' $sid
Set-Content -Path $cfg -Value $lines -Encoding Unicode
secedit /import /db $sdb /cfg $cfg /areas USER_RIGHTS | Out-Null
secedit /configure /db $sdb /areas USER_RIGHTS | Out-Null
gpupdate /target:computer /force | Out-Null
Remove-Item $cfg,$sdb -Force -ErrorAction SilentlyContinue

# UAC FILTRA este privilegio en un inicio de sesion INTERACTIVO (token filtrado, como a un admin):
# en la consola whoami /priv no lo mostraria. Se ve entrando por RED: WinRM.
Enable-PSRemoting -Force -SkipNetworkProfileCheck | Out-Null
Add-LocalGroupMember -SID 'S-1-5-32-580' -Member lowpriv -ErrorAction SilentlyContinue   # Usuarios de administracion remota

# Win11: DESHABILITAR el Spooler (hardening) -> PrintSpoofer falla, usar GodPotato
Stop-Service -Name Spooler -Force -ErrorAction SilentlyContinue
Set-Service -Name Spooler -StartupType Disabled

Write-Host "`n[+] PoC2 (Win11): 'lowpriv' tiene SeImpersonate. Spooler DESHABILITADO." -ForegroundColor Green
Write-Host "[i] IMPORTANTE: en la consola UAC filtra el privilegio. Entra por WinRM:" -ForegroundColor Yellow
Write-Host "      desde Kali:  evil-winrm -i <IP> -u lowpriv -p 'Lab12345!'" -ForegroundColor Yellow
Write-Host "      en la VM:    Enter-PSSession localhost -Credential lowpriv" -ForegroundColor Yellow
Write-Host "[i] Luego enumerate.ps1 y exploit.ps1 (GodPotato)." -ForegroundColor Yellow
