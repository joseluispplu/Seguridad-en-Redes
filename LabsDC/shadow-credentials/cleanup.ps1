#requires -RunAsAdministrator
# === EJECUTAR EN: DC01 (como Domain Admin) ===
# Revierte el lab: limpia msDS-KeyCredentialLink de la victima, quita la ACE y borra cuentas.
param(
    [string]$Low    = 'lowpriv',
    [string]$Victim = 'victima'
)
$ErrorActionPreference = 'SilentlyContinue'
Import-Module ActiveDirectory

$victimDN = (Get-ADUser $Victim).DistinguishedName

# 1. Borrar cualquier Shadow Credential sembrada
Set-ADObject -Identity $victimDN -Clear 'msDS-KeyCredentialLink'

# 2. Quitar la ACE de lowpriv sobre la victima
$sid = (Get-ADUser $Low).SID
$acl = Get-Acl "AD:$victimDN"
$acl.Access | Where-Object { $_.IdentityReference -eq $sid -or $_.IdentityReference -match $Low } |
    ForEach-Object { $acl.RemoveAccessRule($_) | Out-Null }
Set-Acl "AD:$victimDN" $acl

# 3. Borrar cuentas de laboratorio
Remove-ADUser -Identity $Low -Confirm:$false
Remove-ADUser -Identity $Victim -Confirm:$false

Write-Host "[+] Revertido: msDS-KeyCredentialLink limpiado, ACE quitada y cuentas borradas." -ForegroundColor Green
Write-Host "[!] DEFENSA: vigilar escrituras en msDS-KeyCredentialLink (evento 5136) y permisos de escritura sobre objetos." -ForegroundColor Red
