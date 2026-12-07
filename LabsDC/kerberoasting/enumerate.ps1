# enumerate.ps1  (DC01) -- paso B: cuentas de usuario con SPN.
setspn -Q */* | findstr /v "CN=DC01 CN=WS0"
Get-ADUser -Filter 'servicePrincipalName -like "*"' -Properties servicePrincipalName, PasswordLastSet |
    Select-Object Name, servicePrincipalName, PasswordLastSet | Format-Table -AutoSize
Write-Host '[i] krbtgt tambien tiene SPN, pero su clave es aleatoria: no se rompe.'
