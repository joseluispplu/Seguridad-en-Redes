#requires -RunAsAdministrator
# setup-vulnerable.ps1  (WS02, administrador) -- paso B del ejercicio S4U2self.
# --- comun a los scripts de PowerShell: ensena cada comando antes de ejecutarlo ---
function Paso([string]$Letra, [string]$Que, [scriptblock]$Cmd) {
    Write-Host "`n[$Letra] $Que" -ForegroundColor Cyan
    Write-Host ("    PS> " + $Cmd.ToString().Trim()) -ForegroundColor Gray
    $r = Read-Host "    Intro para ejecutarlo, s para saltarlo"
    if ($r -ne 's') { & $Cmd }
}
Set-Location C:\Windows\System32\inetsrv
Paso 'B1' 'El grupo de aplicaciones Intranet, a la identidad por defecto de IIS' {
    .\appcmd set apppool Intranet /processModel.identityType:ApplicationPoolIdentity
}
Paso 'B2' 'Reciclarlo para que w3wp.exe arranque con la nueva identidad' {
    .\appcmd recycle apppool /apppool.name:Intranet
    .\appcmd list apppool Intranet /text:processModel.identityType
}
Write-Host "`n[C] En la webshell: whoami -> iis apppool\intranet" -ForegroundColor Yellow
