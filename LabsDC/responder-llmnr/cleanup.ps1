#requires -RunAsAdministrator
# cleanup.ps1  (DC01, administrador) -- deshace defensa.ps1. Lo mas limpio: la instantanea AD-base.
param([string]$Ambito = '10.0.2.0')
# --- comun a los scripts de PowerShell: ensena cada comando antes de ejecutarlo ---
function Paso([string]$Letra, [string]$Que, [scriptblock]$Cmd) {
    Write-Host "`n[$Letra] $Que" -ForegroundColor Cyan
    Write-Host ("    PS> " + $Cmd.ToString().Trim()) -ForegroundColor Gray
    $r = Read-Host "    Intro para ejecutarlo, s para saltarlo"
    if ($r -ne 's') { & $Cmd }
}
Paso 'R1' 'Borrar la GPO (y sus vinculos)' { Remove-GPO -Name 'Desactivar LLMNR' }
Paso 'R2' 'Quitar la opcion 001 del ambito' {
    Remove-DhcpServerv4OptionValue -ScopeId $Ambito -VendorClass 'Microsoft Windows 2000 Options' -OptionId 1
}
