#requires -RunAsAdministrator
# === EJECUTAR EN: DC01 (como Domain Admin) ===
# Marca un host miembro con DELEGACION NO RESTRINGIDA (Unconstrained Delegation).
# Necesita el modulo ActiveDirectory (RSAT-AD-PowerShell) y privilegio SeEnableDelegation
# (lo tiene Domain Admin). Dominio AD de laboratorio AISLADO. Solo educativo.
param([string]$TargetHost = 'WEB01')   # host miembro donde el alumno tiene admin/SYSTEM
$ErrorActionPreference = 'Stop'
Import-Module ActiveDirectory

$c = Get-ADComputer -Identity $TargetHost -Properties TrustedForDelegation, userAccountControl
Write-Host "[*] Antes:  TrustedForDelegation = $($c.TrustedForDelegation)" -ForegroundColor Cyan

# Activar Unconstrained Delegation
Set-ADComputer -Identity $TargetHost -TrustedForDelegation $true

$c2 = Get-ADComputer -Identity $TargetHost -Properties TrustedForDelegation, userAccountControl
Write-Host "[+] Despues: TrustedForDelegation = $($c2.TrustedForDelegation)" -ForegroundColor Green
Write-Host ("[i] userAccountControl = {0}  (flag TRUSTED_FOR_DELEGATION 0x80000 activo)" -f $c2.userAccountControl) -ForegroundColor Yellow
Write-Host "[i] Reinicia $TargetHost (o espera) para que aplique. Luego enumerate.ps1 / exploit.ps1 en $TargetHost." -ForegroundColor Yellow
Write-Host "[!] Tambien necesitas el Print Spooler ACTIVO en DC01 para el Printer Bug (coercion)." -ForegroundColor DarkYellow
