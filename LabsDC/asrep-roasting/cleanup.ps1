#requires -RunAsAdministrator
# cleanup.ps1  (DC01, administrador) -- revertir: empleado2 vuelve a pedir preautenticacion.
# --- comun a los scripts de PowerShell: ensena cada comando antes de ejecutarlo ---
function Paso([string]$Letra, [string]$Que, [scriptblock]$Cmd) {
    Write-Host "`n[$Letra] $Que" -ForegroundColor Cyan
    Write-Host ("    PS> " + $Cmd.ToString().Trim()) -ForegroundColor Gray
    $r = Read-Host "    Intro para ejecutarlo, s para saltarlo"
    if ($r -ne 's') { & $Cmd }
}
Paso 'R' 'Exigir la preautenticacion a empleado2' { Set-ADAccountControl empleado2 -DoesNotRequirePreAuth $false }
