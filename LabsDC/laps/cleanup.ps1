#requires -RunAsAdministrator
# cleanup.ps1  (Admin, DC) — elimina el equipo sintetico, la OU, el usuario lector.
Import-Module ActiveDirectory -ErrorAction SilentlyContinue
Remove-ADComputer -Identity 'LAPSCLIENT' -Confirm:$false -ErrorAction SilentlyContinue
$domDN = (Get-ADDomain).DistinguishedName
Get-ADOrganizationalUnit -Filter "Name -eq 'LAB_LAPS'" -ErrorAction SilentlyContinue |
    ForEach-Object {
        Set-ADOrganizationalUnit -Identity $_ -ProtectedFromAccidentalDeletion $false -ErrorAction SilentlyContinue
        Remove-ADOrganizationalUnit -Identity $_ -Recursive -Confirm:$false -ErrorAction SilentlyContinue
    }
Remove-ADUser -Identity 'lapsreader' -Confirm:$false -ErrorAction SilentlyContinue
Write-Host "[+] Equipo LAPSCLIENT, OU LAB_LAPS y usuario lapsreader eliminados."
