#requires -RunAsAdministrator
# cleanup.ps1  (DC01, administrador del dominio) -- revertir el ejercicio WSUS por HTTP.
Import-Module GroupPolicy
# --- comun a los scripts de PowerShell: ensena cada comando antes de ejecutarlo ---
function Paso([string]$Letra, [string]$Que, [scriptblock]$Cmd) {
    Write-Host "`n[$Letra] $Que" -ForegroundColor Cyan
    Write-Host ("    PS> " + $Cmd.ToString().Trim()) -ForegroundColor Gray
    $r = Read-Host "    Intro para ejecutarlo, s para saltarlo"
    if ($r -ne 's') { & $Cmd }
}
Paso 'R' 'Borrar la GPO AD44-WSUS (y su vinculo)' { Remove-GPO -Name 'AD44-WSUS' }
Write-Host "[i] En WS01, como administrador: net localgroup Administradores CORP\empleado1 /del ; gpupdate /force" -ForegroundColor Yellow
