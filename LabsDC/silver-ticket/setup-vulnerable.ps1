#requires -RunAsAdministrator
# === EJECUTAR EN: DC01 (como Domain Admin) ===
# Monta la condicion para un Silver Ticket: una cuenta de SERVICIO con SPN y contrasena DEBIL.
# Al ser kerberoasteable, el atacante crackea su contrasena -> deriva su hash NT -> FORJA un
# TGS (Silver Ticket) para ESE SPN suplantando a quien quiera. No contacta con el DC al usar
# el ticket (solo habla con el servicio), por lo que es muy sigiloso.
# Dominio AD de laboratorio AISLADO. Solo educativo.
param(
    [string]$Svc  = 'svc_mssql',
    [string]$Pass = 'Summer2024',                # debil a proposito (kerberoast -> crack)
    [string]$Spn  = 'MSSQLSvc/dc01.LABDOMAIN:1433'  # ajusta al FQDN real de tu DC
)
$ErrorActionPreference = 'Stop'
Import-Module ActiveDirectory

if (-not (Get-ADUser -Filter "sAMAccountName -eq '$Svc'" -ErrorAction SilentlyContinue)) {
    New-ADUser -Name $Svc -SamAccountName $Svc -Enabled $true `
        -AccountPassword (ConvertTo-SecureString $Pass -AsPlainText -Force) -PasswordNeverExpires $true
    Write-Host "[+] Cuenta de servicio $Svc / $Pass creada." -ForegroundColor Green
}
# Registrar el SPN -> la cuenta pasa a ser kerberoasteable
setspn -S $Spn $Svc

$sid = (Get-ADDomain).DomainSID.Value
Write-Host "`n[i] SPN registrado : $Spn" -ForegroundColor Yellow
Write-Host "[i] Domain SID     : $sid" -ForegroundColor Yellow
Write-Host "[i] El atacante: 1) Kerberoast a $Svc, 2) crackea '$Pass', 3) forja el Silver Ticket." -ForegroundColor Yellow
Write-Host "[i] Verifica:  setspn -L $Svc   /   GetUserSPNs.py" -ForegroundColor Gray
