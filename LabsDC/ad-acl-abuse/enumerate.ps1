# === EJECUTAR EN: un miembro del dominio (como 'lowpriv') ===
# Localiza los ACEs interesantes que TENGO yo (lowpriv) sobre otros objetos del dominio.
$ErrorActionPreference = 'SilentlyContinue'
Import-Module ActiveDirectory

$me = (Get-ADUser -Identity 'lowpriv').SID.Value
$rightsInteresantes = 'GenericAll','GenericWrite','WriteDacl','WriteOwner','WriteProperty','ExtendedRight','Self'

Write-Host "[*] ACEs donde 'lowpriv' tiene derechos peligrosos (sobre usuarios/grupos/dominio):" -ForegroundColor Cyan
$targets = @()
$targets += Get-ADUser  -Filter * | Select-Object -Expand DistinguishedName
$targets += Get-ADGroup -Filter * | Select-Object -Expand DistinguishedName
$targets += (Get-ADDomain).DistinguishedName
foreach ($dn in $targets) {
    $acl = Get-Acl -Path "AD:\$dn"
    foreach ($a in $acl.Access) {
        if ($a.AccessControlType -eq 'Allow' -and $a.IdentityReference.Translate([System.Security.Principal.SecurityIdentifier]).Value -eq $me) {
            $r = $a.ActiveDirectoryRights.ToString()
            if ($rightsInteresantes | Where-Object { $r -match $_ }) {
                "{0,-22} {1}" -f $r, $dn
            }
        }
    }
}

Write-Host "`n[i] Equivalente y mas potente: PowerView" -ForegroundColor Yellow
Write-Host "      Find-InterestingDomainAcl -ResolveGUIDs | ? IdentityReferenceName -eq 'lowpriv'" -ForegroundColor Yellow
Write-Host "      Get-DomainObjectAcl -Identity <obj> -ResolveGUIDs   ·   o BloodHound (rutas de ataque por ACEs)." -ForegroundColor Yellow
Write-Host "[i] Cada ACE -> su exploit:  ForceChangePassword/AddMember/WriteDacl(DCSync)/GenericAll-WriteOwner/GenericWrite(Kerberoast)." -ForegroundColor Cyan
