# === EJECUTAR EN: cualquier miembro del dominio ===
# Localiza delegacion CONSTRAINED (msDS-AllowedToDelegateTo), RBCD ya escrito
# (msDS-AllowedToActOnBehalfOfOtherIdentity) y, sobre todo, QUIEN tiene escritura
# sobre objetos de equipo (el ACE que HABILITA el RBCD = paso 0).
$ErrorActionPreference = 'SilentlyContinue'
Import-Module ActiveDirectory

Write-Host "[*] Constrained delegation (msDS-AllowedToDelegateTo):" -ForegroundColor Cyan
Get-ADObject -Filter {msDS-AllowedToDelegateTo -like '*'} -Properties msDS-AllowedToDelegateTo, TrustedToAuthForDelegation |
    Select-Object Name, @{n='DelegateTo';e={$_.'msDS-AllowedToDelegateTo' -join '; '}}, TrustedToAuthForDelegation |
    Format-Table -Auto

Write-Host "[*] RBCD ya escrito (msDS-AllowedToActOnBehalfOfOtherIdentity):" -ForegroundColor Cyan
Get-ADComputer -Filter * -Properties msDS-AllowedToActOnBehalfOfOtherIdentity |
    Where-Object { $_.'msDS-AllowedToActOnBehalfOfOtherIdentity' } |
    Select-Object Name | Format-Table -Auto

Write-Host "[*] ACEs de ESCRITURA sobre equipos (habilitan RBCD) por principals no privilegiados:" -ForegroundColor Cyan
$mask = [System.DirectoryServices.ActiveDirectoryRights]'GenericAll,GenericWrite,WriteDacl,WriteOwner,WriteProperty'
$skip = 'Domain Admins|Enterprise Admins|Administrators|Account Operators|Domain Controllers|Enterprise Domain Controllers|Key Admins|SYSTEM|BUILTIN|NT AUTHORITY|S-1-5-32|S-1-5-9|Cert Publishers|SELF'
foreach ($c in Get-ADComputer -Filter *) {
    $acl = Get-Acl -Path "AD:\$($c.DistinguishedName)"
    foreach ($a in $acl.Access) {
        if ($a.AccessControlType -eq 'Allow' -and ($a.ActiveDirectoryRights -band $mask)) {
            $id = $a.IdentityReference.Value
            if ($id -notmatch $skip) {
                "{0,-16} {1,-30} {2}" -f $c.Name, $a.ActiveDirectoryRights, $id
            }
        }
    }
}

Write-Host "`n[*] ms-DS-MachineAccountQuota (¿puedo crear cuentas de equipo para el RBCD?):" -ForegroundColor Cyan
(Get-ADObject (Get-ADDomain).DistinguishedName -Properties ms-DS-MachineAccountQuota).'ms-DS-MachineAccountQuota'

Write-Host "`n[i] Equivalentes: PowerView Get-DomainUser -TrustedToAuth / Get-DomainObjectAcl · Impacket findDelegation.py · BloodHound." -ForegroundColor Yellow
Write-Host "[i] Constrained -> exploit-constrained.ps1   ·   GenericWrite sobre un equipo -> exploit-rbcd.ps1" -ForegroundColor Yellow
