#requires -RunAsAdministrator
# === EJECUTAR EN: DC01 (como Domain Admin) ===
# sAMAccountName Spoofing / noPac (CVE-2021-42278 + CVE-2021-42287).
# Condiciones del ataque:
#   1) DC SIN PARCHEAR (parche de noviembre-2021). Es la PRECONDICION del lab (no se "recrea").
#   2) ms-DS-MachineAccountQuota > 0 (default 10) -> un usuario normal puede crear cuentas de equipo.
# El setup garantiza MAQ>0 y crea 'lowpriv'. Dominio AD de laboratorio AISLADO. Solo educativo.
param(
    [string]$LowPriv = 'lowpriv',
    [string]$LowPass = 'Lab12345!'
)
$ErrorActionPreference = 'Stop'
Import-Module ActiveDirectory

# 1. Usuario sin privilegios (el atacante)
if (-not (Get-ADUser -Filter "SamAccountName -eq '$LowPriv'")) {
    New-ADUser -Name $LowPriv -SamAccountName $LowPriv `
        -AccountPassword (ConvertTo-SecureString $LowPass -AsPlainText -Force) `
        -Enabled $true -PasswordNeverExpires $true
}

# 2. Garantizar MachineAccountQuota > 0 (default 10) para que lowpriv pueda crear equipos
$dn = (Get-ADDomain).DistinguishedName
Set-ADObject -Identity $dn -Replace @{'ms-DS-MachineAccountQuota' = 10}
$maq = (Get-ADObject $dn -Properties 'ms-DS-MachineAccountQuota').'ms-DS-MachineAccountQuota'

Write-Host "`n[+] 'lowpriv' ($LowPass) creado." -ForegroundColor Green
Write-Host "[+] ms-DS-MachineAccountQuota = $maq  -> un usuario normal puede crear cuentas de equipo." -ForegroundColor Green
Write-Host "[i] REQUISITO CLAVE: el DC debe estar SIN PARCHEAR (CVE-2021-42278/42287)." -ForegroundColor Yellow
Write-Host "[i] Sigue (como lowpriv) con enumerate.ps1 y exploit.ps1." -ForegroundColor Yellow
