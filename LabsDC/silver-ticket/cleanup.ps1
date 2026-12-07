#requires -RunAsAdministrator
# === EJECUTAR EN: DC01 (como Domain Admin) ===
# Revierte el lab: quita el SPN y borra la cuenta de servicio.
param(
    [string]$Svc = 'svc_mssql',
    [string]$Spn = 'MSSQLSvc/dc01.LABDOMAIN:1433'
)
$ErrorActionPreference = 'SilentlyContinue'
Import-Module ActiveDirectory

setspn -D $Spn $Svc
Remove-ADUser -Identity $Svc -Confirm:$false

Write-Host "[+] SPN eliminado y cuenta '$Svc' borrada." -ForegroundColor Green
Write-Host "[!] DEFENSA: contrasenas largas/gMSA en cuentas de servicio (anti-kerberoast)." -ForegroundColor Red
Write-Host "[i] Un Silver Ticket se invalida al cambiar la contrasena de la cuenta del servicio." -ForegroundColor Yellow
Write-Host "[i] Activa la firma del PAC (KB5008380/KB5020805) para frenar tickets forjados." -ForegroundColor Yellow
