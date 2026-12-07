#requires -RunAsAdministrator
# === EJECUTAR EN: DC01 (como Domain Admin) ===
# Revierte AMBOS escenarios (constrained + RBCD) y borra los objetos de laboratorio.
param(
    [string]$Svc     = 'svc_web',
    [string]$Target  = 'WEB01',
    [string]$EvilPC  = 'evilpc',
    [string]$LowPriv = 'lowpriv'
)
$ErrorActionPreference = 'SilentlyContinue'
Import-Module ActiveDirectory

# --- Constrained: quitar delegacion + protocol transition y borrar la cuenta de servicio ---
Set-ADUser -Identity $Svc -Clear 'msDS-AllowedToDelegateTo'
Set-ADAccountControl -Identity $Svc -TrustedToAuthForDelegation $false
Remove-ADUser -Identity $Svc -Confirm:$false

# --- RBCD: quitar el ACE de lowpriv sobre el objetivo, limpiar el atributo y borrar equipos ---
$comp = Get-ADComputer -Identity $Target
if ($comp) {
    $dn  = "AD:\$($comp.DistinguishedName)"
    $sid = (Get-ADUser -Identity $LowPriv).SID
    if ($sid) {
        $acl = Get-Acl -Path $dn
        $acl.PurgeAccessRules($sid)          # elimina TODOS los ACE de lowpriv sobre el objeto
        Set-Acl -Path $dn -AclObject $acl
    }
    Set-ADComputer -Identity $Target -Clear 'msDS-AllowedToActOnBehalfOfOtherIdentity'
}
Remove-ADComputer -Identity $Target -Confirm:$false
Remove-ADComputer -Identity $EvilPC -Confirm:$false
Remove-ADUser     -Identity $LowPriv -Confirm:$false

Write-Host "[+] Revertido: constrained + RBCD (ACE, atributo, $Target`$, $EvilPC`$) y cuentas borradas." -ForegroundColor Green
Write-Host "[i] Si llegaste a usar tickets, reinicia los hosts afectados para limpiar la cache Kerberos." -ForegroundColor Yellow
