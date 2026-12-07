# === EJECUTAR EN: cualquier equipo del dominio ===
# Antes/despues: muestra el SIDHistory del usuario objetivo y busca DCs "extra" (rogue) en
# la particion de Configuracion (residuos de un DCShadow interrumpido).
param([string]$User='lowpriv')
$ErrorActionPreference='SilentlyContinue'
Import-Module ActiveDirectory

Write-Host "== SIDHistory de $User ==" -ForegroundColor Cyan
(Get-ADUser $User -Properties SIDHistory).SIDHistory | ForEach-Object { Write-Host "  $_" }
$daSid=(Get-ADGroup 'Domain Admins').SID.Value
if ((Get-ADUser $User -Properties SIDHistory).SIDHistory.Value -contains $daSid) {
    Write-Host "[!] $User TIENE el SID de Domain Admins en SIDHistory -> es DA efectivo." -ForegroundColor Red
}

Write-Host "`n== nTDSDSA (DCs registrados; vigila uno que no reconozcas) ==" -ForegroundColor Cyan
$cfg=(Get-ADRootDSE).configurationNamingContext
Get-ADObject -SearchBase "CN=Sites,$cfg" -LDAPFilter '(objectClass=nTDSDSA)' -Properties whenCreated |
    Select-Object whenCreated,DistinguishedName | Format-Table -Auto
