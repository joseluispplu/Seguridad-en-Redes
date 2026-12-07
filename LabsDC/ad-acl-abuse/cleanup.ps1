#requires -RunAsAdministrator
# === EJECUTAR EN: DC01 (como Domain Admin) ===
# Revierte TODOS los ACEs concedidos a lowpriv (y los que el se auto-concedio: DCSync), deshace
# pertenencias/SPN/owner y borra los objetos de laboratorio.
$ErrorActionPreference = 'SilentlyContinue'
Import-Module ActiveDirectory

$sid = (Get-ADUser -Identity 'lowpriv').SID
$dom = Get-ADDomain

function Purge($dn) {
    if (-not $dn) { return }
    $p = "AD:\$dn"; $acl = Get-Acl -Path $p
    $acl.PurgeAccessRules($sid)          # elimina TODOS los ACE de lowpriv sobre el objeto
    Set-Acl -Path $p -AclObject $acl
}

# 1) Quitar los ACE de lowpriv de cada objetivo (incluye el DCSync que se auto-concedio en el dominio)
Purge (Get-ADUser victim).DistinguishedName
Purge (Get-ADGroup -Identity "$($dom.DomainSID.Value)-512").DistinguishedName   # Domain Admins
Purge $dom.DistinguishedName
Purge (Get-ADUser svc_takeover).DistinguishedName
Purge (Get-ADUser svc_owner).DistinguishedName
Purge (Get-ADUser svc_kerb).DistinguishedName

# 2) Sacar a lowpriv de Domain Admins (por si el AddMember se ejecuto) y limpiar SPN de svc_kerb
Remove-ADGroupMember -Identity (Get-ADGroup -Identity "$($dom.DomainSID.Value)-512") -Members lowpriv -Confirm:$false
Set-ADUser svc_kerb -ServicePrincipalNames $null

# 3) Borrar los objetos de laboratorio
'lowpriv','victim','svc_takeover','svc_owner','svc_kerb' | ForEach-Object {
    Remove-ADUser -Identity $_ -Confirm:$false
}

Write-Host "[+] Limpiado: ACEs revertidos (incl. DCSync), lowpriv fuera de Domain Admins, SPN/cuentas borradas." -ForegroundColor Green
Write-Host "[i] Si se llego a hacer DCSync, considera rotar krbtgt (x2) y revisar cuentas creadas." -ForegroundColor Yellow
