# === EJECUTAR EN: un miembro del dominio (basta un usuario de dominio) ===
# Localiza las cuentas con "cifrado reversible" activado: son las que un DCSync
# devolvera con la contrasena EN CLARO (campo Primary:CLEARTEXT).  MITRE T1556.005.
$ErrorActionPreference = 'SilentlyContinue'
Import-Module ActiveDirectory

Write-Host "[*] Cuentas con AllowReversiblePasswordEncryption = TRUE:" -ForegroundColor Cyan
Get-ADUser -Filter { AllowReversiblePasswordEncryption -eq $true } -Properties AllowReversiblePasswordEncryption |
    Select-Object Name, sAMAccountName | Format-Table -AutoSize

Write-Host "[*] Metodo equivalente por el bit UAC (ENCRYPTED_TEXT_PWD_ALLOWED = 0x80 = 128):" -ForegroundColor Cyan
Get-ADUser -LDAPFilter "(userAccountControl:1.2.840.113556.1.4.803:=128)" |
    Select-Object Name, sAMAccountName | Format-Table -AutoSize

Write-Host "[i] Desde Linux (nxc / ldapsearch):" -ForegroundColor Yellow
Write-Host "      nxc ldap DC -d LAB.local -u user -p 'Pass' --query '(userAccountControl:1.2.840.113556.1.4.803:=128)' ''"
Write-Host "      ldapsearch -x -H ldap://DC -D user@LAB.local -w Pass -b 'dc=LAB,dc=local' '(userAccountControl:1.2.840.113556.1.4.803:=128)' sAMAccountName"
Write-Host "[i] Si el flag esta puesto pero la pass NO se ha cambiado despues, aun no hay texto claro almacenado." -ForegroundColor Yellow
