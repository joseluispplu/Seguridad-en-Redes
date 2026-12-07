#requires -RunAsAdministrator
# === EJECUTAR EN: DC01 (como Domain Admin) ===
# Revierte la persistencia: saca a lowpriv de Domain Admins, quita la ACE de AdminSDHolder,
# fuerza SDProp (para que limpie la ACE estampada en Domain Admins) y borra la cuenta.
param([string]$User = 'lowpriv')
$ErrorActionPreference = 'SilentlyContinue'
Import-Module ActiveDirectory

# 1. Sacarlo del grupo
Remove-ADGroupMember -Identity 'Domain Admins'       -Members $User -Confirm:$false
Remove-ADGroupMember -Identity 'Admins. del dominio'  -Members $User -Confirm:$false

# 2. Quitar la ACE de lowpriv en AdminSDHolder
$dn  = "CN=AdminSDHolder,CN=System,$((Get-ADDomain).DistinguishedName)"
$sid = (Get-ADUser $User).SID
$acl = Get-Acl "AD:$dn"
$acl.Access | Where-Object { $_.IdentityReference -eq $sid -or $_.IdentityReference -match $User } |
    ForEach-Object { $acl.RemoveAccessRule($_) | Out-Null }
Set-Acl "AD:$dn" $acl

# 3. Forzar SDProp para limpiar la ACE estampada en los grupos protegidos
$r = [ADSI]"LDAP://RootDSE"; $r.UsePropertyCache=$false
$r.Put("runProtectAdminGroupsTask",1); $r.SetInfo()

# 4. Borrar la cuenta
Remove-ADUser -Identity $User -Confirm:$false

Write-Host "[+] Revertido: ACE quitada de AdminSDHolder, SDProp ejecutado, '$User' borrado." -ForegroundColor Green
Write-Host "[!] DEFENSA: auditar la ACL de AdminSDHolder; SDProp deberia REVERTIR ACEs no autorizadas." -ForegroundColor Red
