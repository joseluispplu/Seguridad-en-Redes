#requires -RunAsAdministrator
# === EJECUTAR EN: DC01 (como Domain Admin) ===
# Revierte la PoC: quita la DLL del servicio DNS, lo reinicia, saca al usuario de DnsAdmins
# y borra las cuentas de laboratorio.
param(
    [string]$User = 'dnsguy',
    [string]$Pwned = 'pwned'
)
$ErrorActionPreference = 'SilentlyContinue'
Import-Module ActiveDirectory

# 1. Quitar la DLL maliciosa del servicio DNS y reiniciarlo a un estado limpio
reg delete "HKLM\SYSTEM\CurrentControlSet\Services\DNS\Parameters" /v ServerLevelPluginDll /f
sc.exe stop  dns | Out-Null
Start-Sleep -Seconds 2
sc.exe start dns | Out-Null

# 2. Deshacer la mala config y borrar cuentas
Remove-ADGroupMember -Identity 'DnsAdmins' -Members $User -Confirm:$false
Remove-ADUser -Identity $User -Confirm:$false

# 3. Limpiar el usuario creado por el payload (si llego a ejecutarse)
Remove-ADGroupMember -Identity 'Domain Admins'      -Members $Pwned -Confirm:$false
Remove-ADGroupMember -Identity 'Admins. del dominio' -Members $Pwned -Confirm:$false
Remove-ADUser -Identity $Pwned -Confirm:$false

Write-Host "[+] Revertido: ServerLevelPluginDll borrado, DNS reiniciado, '$User' fuera de DnsAdmins, cuentas borradas." -ForegroundColor Green
Write-Host "[i] Verifica que el servicio DNS esta 'Running':  Get-Service dns" -ForegroundColor Yellow
