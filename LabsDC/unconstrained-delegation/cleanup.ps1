#requires -RunAsAdministrator
# === EJECUTAR EN: DC01 (como Domain Admin) ===
# Quita la delegacion no restringida del host y deja el dominio como estaba.
param([string]$TargetHost = 'WEB01')
$ErrorActionPreference = 'SilentlyContinue'
Import-Module ActiveDirectory

Set-ADComputer -Identity $TargetHost -TrustedForDelegation $false
$c = Get-ADComputer -Identity $TargetHost -Properties TrustedForDelegation
Write-Host "[+] TrustedForDelegation de $TargetHost = $($c.TrustedForDelegation) (debe ser False)." -ForegroundColor Green
Write-Host "[i] Reinicia $TargetHost para limpiar TGTs cacheados en memoria (LSASS)." -ForegroundColor Yellow
Write-Host "[i] Si usaste DCSync/Golden Ticket: rota DOS VECES la contraseña de krbtgt." -ForegroundColor DarkYellow
