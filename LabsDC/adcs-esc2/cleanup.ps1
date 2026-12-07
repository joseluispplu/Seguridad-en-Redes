#requires -RunAsAdministrator
# === EJECUTAR EN: DC/CA (como Domain Admin) ===
param([string]$Low='lowpriv',[string]$Template='ESC2Vuln')
$ErrorActionPreference='SilentlyContinue'
Import-Module ActiveDirectory
certutil -SetCATemplates "-$Template" | Out-Null
$cfg=(Get-ADRootDSE).configurationNamingContext
Remove-ADObject -Identity "CN=$Template,CN=Certificate Templates,CN=Public Key Services,CN=Services,$cfg" -Recursive -Confirm:$false
Remove-ADUser -Identity $Low -Confirm:$false
Write-Host "[+] Plantilla '$Template' despublicada y borrada; usuario '$Low' eliminado." -ForegroundColor Green
Write-Host "[!] DEFENSA: no usar EKU 'Any Purpose'/sin EKU en plantillas con enroll amplio;" -ForegroundColor Red
Write-Host "    restringir el rol Certificate Request Agent y exigir aprobacion del manager." -ForegroundColor Red
