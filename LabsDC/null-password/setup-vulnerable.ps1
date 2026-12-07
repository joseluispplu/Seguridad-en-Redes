#requires -RunAsAdministrator
# setup-vulnerable.ps1  (DC01, administrador) -- pasos A, B y C del ejercicio del Tema 4.2.
param([Parameter(Mandatory=$true)][string]$Usuario2)   # <tu_nombre>2
Import-Module ActiveDirectory
# --- comun a los scripts de PowerShell: ensena cada comando antes de ejecutarlo ---
function Paso([string]$Letra, [string]$Que, [scriptblock]$Cmd) {
    Write-Host "`n[$Letra] $Que" -ForegroundColor Cyan
    Write-Host ("    PS> " + $Cmd.ToString().Trim()) -ForegroundColor Gray
    $r = Read-Host "    Intro para ejecutarlo, s para saltarlo"
    if ($r -ne 's') { & $Cmd }
}
Paso 'A' 'Crear sinclave: el bit PASSWD_NOTREQD y, al no dar -AccountPassword, la contrasena vacia' {
    New-ADUser -Name sinclave -SamAccountName sinclave -Enabled $true -PasswordNotRequired $true
}
Paso 'B' "Poner el bit a $Usuario2 (conserva su contrasena)" {
    Set-ADAccountControl $Usuario2 -PasswordNotRequired $true
}
Paso 'C' 'Listar las cuentas con el bit (AND bit a bit, regla 1.2.840.113556.1.4.803)' {
    Get-ADUser -LDAPFilter '(userAccountControl:1.2.840.113556.1.4.803:=32)' -Properties userAccountControl |
        Select-Object SamAccountName, Enabled, userAccountControl | Format-Table -AutoSize
}
Write-Host "`n544 = 512 (cuenta normal) + 32 (PASSWD_NOTREQD). Invitado trae el bit de serie, deshabilitada (+2)."
Write-Host "Si sinclave sale deshabilitada: Enable-ADAccount sinclave"
