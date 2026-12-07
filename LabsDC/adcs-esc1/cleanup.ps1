#requires -RunAsAdministrator
# === EJECUTAR EN: DC/CA con AD CS (como Domain Admin) ===
# Revierte el lab: despublica y borra la plantilla vulnerable y el usuario.
param(
    [string]$Low      = 'lowpriv',
    [string]$Template = 'ESC1Vuln'
)
$ErrorActionPreference = 'SilentlyContinue'
Import-Module ActiveDirectory

certutil -SetCATemplates "-$Template" | Out-Null
$cfg  = (Get-ADRootDSE).configurationNamingContext
$dstDN= "CN=$Template,CN=Certificate Templates,CN=Public Key Services,CN=Services,$cfg"
Remove-ADObject -Identity $dstDN -Recursive -Confirm:$false
Remove-ADUser -Identity $Low -Confirm:$false

Write-Host "[+] Plantilla '$Template' despublicada y borrada; usuario '$Low' eliminado." -ForegroundColor Green
Write-Host "[!] DEFENSA: nunca ENROLLEE_SUPPLIES_SUBJECT + Client Auth + enroll para Authenticated Users." -ForegroundColor Red
Write-Host "[i] Exigir aprobacion del manager, auditar plantillas y restringir EKUs." -ForegroundColor Yellow
