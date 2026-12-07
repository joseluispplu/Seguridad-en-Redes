#requires -RunAsAdministrator
<#
  setup-vulnerable.ps1  (Admin, en el DC con AD CS)
  Crea la condicion ESC4: concede a un usuario sin privilegios control total sobre el
  OBJETO de una plantilla de certificado. Solo para lab AISLADO.
#>
$ErrorActionPreference = 'Stop'
Import-Module ActiveDirectory

$Low      = 'lowpriv'
$LowPass  = 'P@ssw0rd123!'
$Template = 'User'          # cambia por una plantilla duplicada si no quieres tocar 'User'

# Usuario lowpriv
if (-not (Get-ADUser -Filter "sAMAccountName -eq '$Low'" -ErrorAction SilentlyContinue)) {
    New-ADUser -Name $Low -SamAccountName $Low -Enabled $true `
        -AccountPassword (ConvertTo-SecureString $LowPass -AsPlainText -Force)
    Write-Host "[+] Usuario $Low / $LowPass creado."
}

# Localizar el objeto de la plantilla en la particion de Configuracion
$cfg = (Get-ADRootDSE).configurationNamingContext
$tplDN = "CN=$Template,CN=Certificate Templates,CN=Public Key Services,CN=Services,$cfg"
if (-not (Get-ADObject -Identity $tplDN -ErrorAction SilentlyContinue)) {
    throw "No existe la plantilla '$Template' en $tplDN (¿AD CS instalado / plantilla publicada?)."
}

# Conceder GenericAll (Full Control) sobre la plantilla a lowpriv -> ESC4
$sid = (Get-ADUser $Low).SID
$acl = Get-Acl -Path "AD:$tplDN"
$ace = New-Object System.DirectoryServices.ActiveDirectoryAccessRule(
        $sid, [System.DirectoryServices.ActiveDirectoryRights]::GenericAll,
        [System.Security.AccessControl.AccessControlType]::Allow)
$acl.AddAccessRule($ace)
Set-Acl -Path "AD:$tplDN" -AclObject $acl

Write-Host "[+] $Low tiene ahora GenericAll sobre la plantilla '$Template' (condicion ESC4)."
Write-Host "[i] Verifica con Certipy:  certipy find -u $Low@<dom> -p '$LowPass' -dc-ip <DC> -vulnerable"
