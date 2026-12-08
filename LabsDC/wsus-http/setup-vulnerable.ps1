#requires -RunAsAdministrator
# setup-vulnerable.ps1  (DC01, administrador del dominio) -- paso A del ejercicio WSUS por HTTP.
Import-Module GroupPolicy
# --- comun a los scripts de PowerShell: ensena cada comando antes de ejecutarlo ---
function Paso([string]$Letra, [string]$Que, [scriptblock]$Cmd) {
    Write-Host "`n[$Letra] $Que" -ForegroundColor Cyan
    Write-Host ("    PS> " + $Cmd.ToString().Trim()) -ForegroundColor Gray
    $r = Read-Host "    Intro para ejecutarlo, s para saltarlo"
    if ($r -ne 's') { & $Cmd }
}
$n = 'AD44-WSUS'
$k = 'HKLM\Software\Policies\Microsoft\Windows\WindowsUpdate'
Paso 'A1' "Crear la GPO $n y vincularla al dominio" { New-GPO $n | New-GPLink -Target 'DC=corp,DC=local' }
Paso 'A2' 'WSUS en http://dc01.corp.local:8530 (HTTP: sin cifrar ni autenticar)' {
    Set-GPRegistryValue -Name $n -Key $k -ValueName WUServer       -Type String -Value 'http://dc01.corp.local:8530'
    Set-GPRegistryValue -Name $n -Key $k -ValueName WUStatusServer -Type String -Value 'http://dc01.corp.local:8530'
    Set-GPRegistryValue -Name $n -Key "$k\AU" -ValueName UseWUServer -Type DWord -Value 1
}
Write-Host "`n[B] En WS01: gpupdate /force  y  reg query HKLM\Software\Policies\Microsoft\Windows\WindowsUpdate /s" -ForegroundColor Yellow
