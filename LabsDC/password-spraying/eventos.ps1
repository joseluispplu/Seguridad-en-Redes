#requires -RunAsAdministrator
# eventos.ps1  (DC01, administrador) -- pasos E y G: estado de empleado2 y lo que queda en el registro.
# --- comun a los scripts de PowerShell: ensena cada comando antes de ejecutarlo ---
function Paso([string]$Letra, [string]$Que, [scriptblock]$Cmd) {
    Write-Host "`n[$Letra] $Que" -ForegroundColor Cyan
    Write-Host ("    PS> " + $Cmd.ToString().Trim()) -ForegroundColor Gray
    $r = Read-Host "    Intro para ejecutarlo, s para saltarlo"
    if ($r -ne 's') { & $Cmd }
}
Paso 'E' 'empleado2: bloqueada y numero de fallos' {
    Get-ADUser empleado2 -Properties LockedOut, badPwdCount | Select-Object Name, LockedOut, badPwdCount
}
Paso 'G' '4768/4771 (Kerberos), 4776 (NTLM) y 4740 (cuenta bloqueada). Kerbrute no deja 4625' {
    Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4768,4771,4776,4740} -MaxEvents 30 |
        Select-Object TimeCreated, Id, Message | Format-Table -Wrap
}
