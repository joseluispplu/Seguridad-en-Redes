#requires -RunAsAdministrator
<#
  cleanup.ps1  (Admin, DC) — quita la condicion ESC4 y el usuario del lab.
  NOTA: si en exploit.sh reconfiguraste la plantilla, restaurala antes con:
    certipy template ... -template <Plantilla> -configuration <Plantilla>.json
  o restaura el snapshot de la VM.
#>
$ErrorActionPreference = 'SilentlyContinue'
Import-Module ActiveDirectory

$Low='lowpriv'; $Template='User'
$cfg=(Get-ADRootDSE).configurationNamingContext
$tplDN="CN=$Template,CN=Certificate Templates,CN=Public Key Services,CN=Services,$cfg"

# Quitar las ACEs de lowpriv sobre la plantilla
try {
    $sid=(Get-ADUser $Low).SID
    $acl=Get-Acl -Path "AD:$tplDN"
    $acl.PurgeAccessRules($sid)
    Set-Acl -Path "AD:$tplDN" -AclObject $acl
    Write-Host "[+] Permisos de $Low sobre '$Template' eliminados."
} catch { Write-Warning "No se pudieron limpiar ACEs: $_" }

Remove-ADUser -Identity $Low -Confirm:$false
Write-Host "[+] Usuario '$Low' eliminado. Recuerda restaurar la plantilla / snapshot."
