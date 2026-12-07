#requires -RunAsAdministrator
# === EJECUTAR EN: DC01 (como Domain Admin) ===
# Monta la mala configuracion: un usuario SIN privilegios miembro del grupo DnsAdmins.
# DnsAdmins puede reconfigurar el servicio DNS (dns.exe corre como SYSTEM en el DC) para
# cargar una DLL arbitraria -> ejecucion como SYSTEM en el DC = Domain Admin de facto.
# Dominio AD de laboratorio AISLADO. Solo educativo.
param(
    [string]$User = 'dnsguy',
    [string]$Pass = 'Lab12345!'
)
$ErrorActionPreference = 'Stop'
Import-Module ActiveDirectory

# 1. Usuario sin privilegios
if (-not (Get-ADUser -Filter "SamAccountName -eq '$User'")) {
    New-ADUser -Name $User -SamAccountName $User `
        -AccountPassword (ConvertTo-SecureString $Pass -AsPlainText -Force) `
        -Enabled $true -PasswordNeverExpires $true
}

# 2. La mala config: meterlo en DnsAdmins (grupo del dominio, NO administrador)
Add-ADGroupMember -Identity 'DnsAdmins' -Members $User

Write-Host "`n[+] '$User' ($Pass) agregado al grupo DnsAdmins." -ForegroundColor Green
Write-Host "[i] DnsAdmins NO es admin del dominio, pero controla el servicio DNS del DC (SYSTEM)." -ForegroundColor Yellow
Write-Host "[i] Comprobar:  Get-ADGroupMember DnsAdmins   /   net group DnsAdmins /domain" -ForegroundColor Yellow
Write-Host "[i] Inicia sesion como '$User' y ejecuta enumerate.ps1 y exploit.ps1." -ForegroundColor Yellow
