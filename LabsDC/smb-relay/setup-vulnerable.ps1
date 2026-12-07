#requires -RunAsAdministrator
# setup-vulnerable.ps1  (WS02, administrador) -- paso A del ejercicio SMB Relay (Tema 4.3).
param([string]$Usuario = 'CORP\empleado1')
# --- comun a los scripts de PowerShell: ensena cada comando antes de ejecutarlo ---
function Paso([string]$Letra, [string]$Que, [scriptblock]$Cmd) {
    Write-Host "`n[$Letra] $Que" -ForegroundColor Cyan
    Write-Host ("    PS> " + $Cmd.ToString().Trim()) -ForegroundColor Gray
    $r = Read-Host "    Intro para ejecutarlo, s para saltarlo"
    if ($r -ne 's') { & $Cmd }
}
Paso 'A' "Un usuario con demasiados permisos: $Usuario, administrador local de WS02" {
    Add-LocalGroupMember -Group Administradores -Member $Usuario
    Get-LocalGroupMember Administradores
}
Write-Host "`n[i] Firma SMB en WS02 (RequireSecuritySignature = False por defecto en estaciones):"
Get-SmbServerConfiguration | Select-Object RequireSecuritySignature, EnableSecuritySignature
