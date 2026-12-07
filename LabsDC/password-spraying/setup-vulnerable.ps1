#requires -RunAsAdministrator
# setup-vulnerable.ps1  (DC01, administrador) -- paso B del ejercicio de spraying (Tema 4.3).
# --- comun a los scripts de PowerShell: ensena cada comando antes de ejecutarlo ---
function Paso([string]$Letra, [string]$Que, [scriptblock]$Cmd) {
    Write-Host "`n[$Letra] $Que" -ForegroundColor Cyan
    Write-Host ("    PS> " + $Cmd.ToString().Trim()) -ForegroundColor Gray
    $r = Read-Host "    Intro para ejecutarlo, s para saltarlo"
    if ($r -ne 's') { & $Cmd }
}
Paso 'B1' 'Bloqueo: 5 intentos fallidos en 10 minutos bloquean la cuenta 10 minutos' {
    Set-ADDefaultDomainPasswordPolicy corp.local -LockoutThreshold 5 `
        -LockoutObservationWindow 00:10:00 -LockoutDuration 00:10:00
    Get-ADDefaultDomainPasswordPolicy | Select-Object LockoutThreshold, LockoutObservationWindow, LockoutDuration
}
Paso 'B2' 'Nombres exactos de las subcategorias de auditoria en este DC' {
    auditpol /list /subcategory:* | Select-String 'Kerberos|credenciales'
}
Paso 'B3' 'Auditar Kerberos (4768/4771) y la validacion de credenciales (4776)' {
    auditpol /set /subcategory:"Servicio de autenticación Kerberos" /success:enable /failure:enable
    auditpol /set /subcategory:"Validación de credenciales" /success:enable /failure:enable
    gpupdate /force
}
