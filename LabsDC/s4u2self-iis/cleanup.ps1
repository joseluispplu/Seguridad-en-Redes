#requires -RunAsAdministrator
# cleanup.ps1  (WS02, administrador) -- revertir el ejercicio S4U2self: Intranet otra vez con CORP\svc_web.
param([Parameter(Mandatory=$true)][string]$Password)    # la de svc_web (Tema 4.3)
# --- comun a los scripts de PowerShell: ensena cada comando antes de ejecutarlo ---
function Paso([string]$Letra, [string]$Que, [scriptblock]$Cmd) {
    Write-Host "`n[$Letra] $Que" -ForegroundColor Cyan
    Write-Host ("    PS> " + $Cmd.ToString().Trim()) -ForegroundColor Gray
    $r = Read-Host "    Intro para ejecutarlo, s para saltarlo"
    if ($r -ne 's') { & $Cmd }
}
Set-Location C:\Windows\System32\inetsrv
Paso 'R1' 'Grupo de aplicaciones Intranet con la cuenta CORP\svc_web' {
    .\appcmd set apppool Intranet /processModel.identityType:SpecificUser `
        /processModel.userName:CORP\svc_web /processModel.password:$Password
}
Paso 'R2' 'Reciclarlo y borrar Rubeus' {
    .\appcmd recycle apppool /apppool.name:Intranet
    Remove-Item C:\Users\Public\r.exe -Force -ErrorAction SilentlyContinue
}
