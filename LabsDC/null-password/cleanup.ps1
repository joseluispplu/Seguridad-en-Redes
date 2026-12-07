#requires -RunAsAdministrator
# cleanup.ps1  (DC01, administrador) -- revertir el ejercicio.
param([Parameter(Mandatory=$true)][string]$Usuario2)
Import-Module ActiveDirectory
# --- comun a los scripts de PowerShell: ensena cada comando antes de ejecutarlo ---
function Paso([string]$Letra, [string]$Que, [scriptblock]$Cmd) {
    Write-Host "`n[$Letra] $Que" -ForegroundColor Cyan
    Write-Host ("    PS> " + $Cmd.ToString().Trim()) -ForegroundColor Gray
    $r = Read-Host "    Intro para ejecutarlo, s para saltarlo"
    if ($r -ne 's') { & $Cmd }
}
Paso 'R1' 'Borrar sinclave' { Remove-ADUser sinclave -Confirm:$false }
Paso 'R2' "Quitar el bit a $Usuario2" { Set-ADAccountControl $Usuario2 -PasswordNotRequired $false }
