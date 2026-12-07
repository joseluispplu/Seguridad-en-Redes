# === EJECUTAR EN: cualquier equipo del dominio (como el usuario lowpriv o DA) ===
# Comprueba que la ACE peligrosa se ha estampado: lowpriv con control sobre Domain Admins.
param([string]$User = 'lowpriv')
$ErrorActionPreference = 'SilentlyContinue'
Import-Module ActiveDirectory

$sid = (Get-ADUser $User).SID.Value
foreach ($obj in @("CN=AdminSDHolder,CN=System,$((Get-ADDomain).DistinguishedName)",
                   (Get-ADGroup 'Domain Admins').DistinguishedName)) {
    Write-Host "`n== ACEs de '$User' sobre $obj ==" -ForegroundColor Cyan
    (Get-Acl "AD:$obj").Access |
        Where-Object { $_.IdentityReference -match $User -or $_.IdentityReference -like "*$sid*" } |
        Select-Object ActiveDirectoryRights, AccessControlType, IdentityReference | Format-Table -Auto
}
Write-Host "[i] Si ves GenericAll sobre Domain Admins, SDProp ya estampo la ACE -> usa exploit.ps1." -ForegroundColor Yellow
