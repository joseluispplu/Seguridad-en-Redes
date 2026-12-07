#requires -RunAsAdministrator
# setup-vulnerable.ps1  (DC01, administrador) -- paso A del ejercicio ESC8 (Tema 4.3).
# --- comun a los scripts de PowerShell: ensena cada comando antes de ejecutarlo ---
function Paso([string]$Letra, [string]$Que, [scriptblock]$Cmd) {
    Write-Host "`n[$Letra] $Que" -ForegroundColor Cyan
    Write-Host ("    PS> " + $Cmd.ToString().Trim()) -ForegroundColor Gray
    $r = Read-Host "    Intro para ejecutarlo, s para saltarlo"
    if ($r -ne 's') { & $Cmd }
}
Paso 'A' 'Instalar la inscripcion web de AD CS (http://dc01.corp.local/certsrv)' {
    Install-WindowsFeature ADCS-Web-Enrollment -IncludeManagementTools
    Install-AdcsWebEnrollment -Force
    Get-WindowsFeature ADCS*
}
