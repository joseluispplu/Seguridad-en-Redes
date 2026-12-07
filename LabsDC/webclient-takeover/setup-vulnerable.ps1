#requires -RunAsAdministrator
# setup-vulnerable.ps1  (WS01, administrador) -- paso A: WebClient arrancado.
# --- comun a los scripts de PowerShell: ensena cada comando antes de ejecutarlo ---
function Paso([string]$Letra, [string]$Que, [scriptblock]$Cmd) {
    Write-Host "`n[$Letra] $Que" -ForegroundColor Cyan
    Write-Host ("    PS> " + $Cmd.ToString().Trim()) -ForegroundColor Gray
    $r = Read-Host "    Intro para ejecutarlo, s para saltarlo"
    if ($r -ne 's') { & $Cmd }
}
Paso 'A' 'Arrancar el servicio WebClient (cliente WebDAV)' {
    Start-Service WebClient
    Get-Service WebClient | Select-Object Name, Status, StartType
}
