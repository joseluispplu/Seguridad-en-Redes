# === EJECUTAR EN: WEB01 o cualquier miembro del dominio ===
# Localiza cuentas (equipos/usuarios) con DELEGACION NO RESTRINGIDA.
# Los DC siempre salen (es normal); el objetivo es encontrar OTROS hosts marcados.
$ErrorActionPreference = 'SilentlyContinue'

Write-Host "[*] Equipos con Unconstrained Delegation (excluye DCs):" -ForegroundColor Cyan
if (Get-Module -ListAvailable ActiveDirectory) {
    Import-Module ActiveDirectory
    Get-ADComputer -Filter {TrustedForDelegation -eq $true -and PrimaryGroupID -ne 516} -Properties TrustedForDelegation |
        Select-Object Name, DNSHostName, TrustedForDelegation | Format-Table -Auto
    Write-Host "[*] Usuarios con TrustedForDelegation:" -ForegroundColor Cyan
    Get-ADUser -Filter {TrustedForDelegation -eq $true} -Properties TrustedForDelegation | Select-Object SamAccountName | Format-Table -Auto
} else {
    # Sin RSAT: por LDAP, flag TRUSTED_FOR_DELEGATION (0x80000 = 524288) en userAccountControl
    Write-Host "[i] Sin modulo AD; via LDAP (userAccountControl & 0x80000):" -ForegroundColor Yellow
    $s = New-Object DirectoryServices.DirectorySearcher
    $s.Filter = '(userAccountControl:1.2.840.113556.1.4.803:=524288)'
    $s.FindAll() | ForEach-Object { Write-Host "    $($_.Properties.name)  ($($_.Properties.distinguishedname))" }
}

Write-Host "`n[i] Equivalente: PowerView  Get-DomainComputer -Unconstrained  ·  BloodHound (Unconstrained)." -ForegroundColor Yellow
Write-Host "[i] Si controlas (admin) uno de esos hosts -> exploit.ps1 (captura el TGT del DC)." -ForegroundColor Yellow
