#requires -RunAsAdministrator
# === EJECUTAR EN: DC01 (como Domain Admin) ===
# Revierte la PoC: borra el usuario objetivo (esto elimina su SIDHistory inyectado) y avisa
# de posibles residuos del DC falso en la particion de Configuracion.
param([string]$User='lowpriv')
$ErrorActionPreference='SilentlyContinue'
Import-Module ActiveDirectory

# Si quieres conservar el usuario, quita solo el SIDHistory:
#   $da=(Get-ADGroup 'Domain Admins').SID
#   Set-ADUser $User -Remove @{ sidHistory = $da.Value }   # requiere permisos; si falla, borra el usuario
Remove-ADGroupMember -Identity 'Domain Admins' -Members $User -Confirm:$false
Remove-ADUser -Identity $User -Confirm:$false
Write-Host "[+] Usuario '$User' borrado (SIDHistory inyectado eliminado con el)." -ForegroundColor Green

Write-Host "[i] Comprueba que no quedan DCs falsos en Configuracion:" -ForegroundColor Yellow
Write-Host "      enumerate.ps1   (mira nTDSDSA recientes que no reconozcas)" -ForegroundColor Gray
Write-Host "    DCShadow suele auto-limpiar su registro tras el /push; si se interrumpio, borra a mano" -ForegroundColor Gray
Write-Host "    el objeto Server/nTDSDSA sobrante en CN=Sites,CN=Configuration." -ForegroundColor Gray
Write-Host "[!] DEFENSA: alertar de altas no autorizadas de nTDSDSA / replicacion desde IPs que no son DCs." -ForegroundColor Red
