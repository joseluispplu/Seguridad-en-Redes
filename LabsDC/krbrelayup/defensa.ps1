#requires -RunAsAdministrator
# defensa.ps1  (DC01, administrador del dominio) -- pasos F, G y H de KrbRelayUp.
Import-Module ActiveDirectory
# --- comun a los scripts de PowerShell: ensena cada comando antes de ejecutarlo ---
function Paso([string]$Letra, [string]$Que, [scriptblock]$Cmd) {
    Write-Host "`n[$Letra] $Que" -ForegroundColor Cyan
    Write-Host ("    PS> " + $Cmd.ToString().Trim()) -ForegroundColor Gray
    $r = Read-Host "    Intro para ejecutarlo, s para saltarlo"
    if ($r -ne 's') { & $Cmd }
}
Paso 'F' 'Que ha cambiado: el equipo EVIL y la delegacion (RBCD) de WS01' {
    Get-ADComputer EVIL
    (Get-ADComputer WS01 -Properties msDS-AllowedToActOnBehalfOfOtherIdentity).'msDS-AllowedToActOnBehalfOfOtherIdentity'.Access
}
Write-Host "`n[G] Exigir la firma LDAP (a mano):" -ForegroundColor Cyan
Write-Host "    gpmc.msc > Default Domain Controllers Policy > Editar > Configuracion del equipo > Directivas >" -ForegroundColor Gray
Write-Host "    Configuracion de Windows > Configuracion de seguridad > Directivas locales > Opciones de seguridad >" -ForegroundColor Gray
Write-Host "    'Controlador de dominio: requisitos de firma de servidor LDAP' = Requerir firma" -ForegroundColor Gray
Read-Host "    Intro cuando este hecho" | Out-Null
Paso 'G2' 'Aplicar la directiva' { gpupdate /force }
Paso 'H' 'Quitar la cuota de equipos y borrar EVIL' {
    Set-ADDomain corp.local -Replace @{'ms-DS-MachineAccountQuota'=0}
    Remove-ADComputer EVIL -Confirm:$false
}
Write-Host "`n[I] En WS01 repite el paso D con -cn EVIL2`$: debe fallar. En Kali, enumerate.sh lo confirma." -ForegroundColor Yellow
