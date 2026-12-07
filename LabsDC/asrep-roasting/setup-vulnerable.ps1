#requires -RunAsAdministrator
# setup-vulnerable.ps1  (DC01, administrador) -- paso A del ejercicio AS-REP Roasting (Tema 4.3).
Import-Module ActiveDirectory
# --- comun a los scripts de PowerShell: ensena cada comando antes de ejecutarlo ---
function Paso([string]$Letra, [string]$Que, [scriptblock]$Cmd) {
    Write-Host "`n[$Letra] $Que" -ForegroundColor Cyan
    Write-Host ("    PS> " + $Cmd.ToString().Trim()) -ForegroundColor Gray
    $r = Read-Host "    Intro para ejecutarlo, s para saltarlo"
    if ($r -ne 's') { & $Cmd }
}
Paso 'A1' 'Cuentas que no piden preautenticacion' {
    Get-ADUser -Filter 'DoesNotRequirePreAuth -eq $true' -Properties DoesNotRequirePreAuth | Select-Object Name
}
Paso 'A2' 'Si no sale empleado2, activarle la opcion (bit 0x400000 de userAccountControl)' {
    Set-ADAccountControl empleado2 -DoesNotRequirePreAuth $true
}
