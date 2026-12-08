#requires -RunAsAdministrator
# cleanup.ps1  (DC01, administrador del dominio) -- revertir el ejercicio GPP cpassword.
Import-Module GroupPolicy
# --- comun a los scripts de PowerShell: ensena cada comando antes de ejecutarlo ---
function Paso([string]$Letra, [string]$Que, [scriptblock]$Cmd) {
    Write-Host "`n[$Letra] $Que" -ForegroundColor Cyan
    Write-Host ("    PS> " + $Cmd.ToString().Trim()) -ForegroundColor Gray
    $r = Read-Host "    Intro para ejecutarlo, s para saltarlo"
    if ($r -ne 's') { & $Cmd }
}
Paso 'R' 'Borrar la GPO AD44-Soporte (y con ella su carpeta de SYSVOL)' { Remove-GPO -Name 'AD44-Soporte' }
