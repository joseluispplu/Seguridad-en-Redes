#requires -RunAsAdministrator
# setup-dirigido.ps1  (DC01, administrador) -- paso E: el error de configuracion.
param([Parameter(Mandatory=$true)][string]$Usuario1,   # <tu_nombre>1
      [string]$Victima = 'CN=empleado1,CN=Users,DC=corp,DC=local')
# --- comun a los scripts de PowerShell: ensena cada comando antes de ejecutarlo ---
function Paso([string]$Letra, [string]$Que, [scriptblock]$Cmd) {
    Write-Host "`n[$Letra] $Que" -ForegroundColor Cyan
    Write-Host ("    PS> " + $Cmd.ToString().Trim()) -ForegroundColor Gray
    $r = Read-Host "    Intro para ejecutarlo, s para saltarlo"
    if ($r -ne 's') { & $Cmd }
}
Paso 'E' "GW = Escribir todas las propiedades (GenericWrite) de CORP\$Usuario1 sobre empleado1" {
    dsacls $Victima /G "CORP\${Usuario1}:GW"
}
