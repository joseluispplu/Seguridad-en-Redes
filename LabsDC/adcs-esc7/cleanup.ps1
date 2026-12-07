#requires -RunAsAdministrator
# === EJECUTAR EN: DC/CA (como Domain Admin) ===
# Revierte ESC7: quita el flag SAN peligroso, los permisos de la CA y el usuario.
param([string]$Low='lowpriv')
$ErrorActionPreference='SilentlyContinue'
Import-Module ActiveDirectory
# Quitar EDITF_ATTRIBUTESUBJECTALTNAME2 si quedo activado
certutil -setreg policy\EditFlags -EDITF_ATTRIBUTESUBJECTALTNAME2 | Out-Null
Restart-Service certsvc
Remove-ADUser -Identity $Low -Confirm:$false
Write-Host "[+] Flag SAN desactivado, certsvc reiniciado, usuario '$Low' borrado." -ForegroundColor Green
Write-Host "[i] Revisa en certsrv que '$Low' ya no tiene ManageCA/ManageCertificates (oficiales)." -ForegroundColor Yellow
Write-Host "[!] DEFENSA: minimo privilegio en la CA; nunca EDITF_ATTRIBUTESUBJECTALTNAME2; auditar roles de la CA." -ForegroundColor Red
