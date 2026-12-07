#requires -RunAsAdministrator
<#
  setup-vulnerable.ps1  (Admin, en el DC)
  Crea un usuario con "cifrado reversible" (AllowReversiblePasswordEncryption)
  para que AD guarde su contrasena de forma RECUPERABLE (no como hash de una via).
  MITRE T1556.005 (Reversible Encryption). Solo para DC de laboratorio AISLADO.
#>
$ErrorActionPreference = 'Stop'
Import-Module ActiveDirectory

$u    = 'reversible'
$pass = 'P@ssw0rdEnClaro!'

# 1) crear el usuario (o reutilizarlo)
if (Get-ADUser -Filter "sAMAccountName -eq '$u'" -ErrorAction SilentlyContinue) {
    Write-Host "[i] El usuario $u ya existe."
} else {
    New-ADUser -Name $u -SamAccountName $u -Enabled $true `
               -AccountPassword (ConvertTo-SecureString $pass -AsPlainText -Force)
    Write-Host "[+] Usuario '$u' creado."
}

# 2) activar el cifrado reversible en la cuenta (flag UAC ENCRYPTED_TEXT_PWD_ALLOWED, 0x80)
Set-ADUser -Identity $u -AllowReversiblePasswordEncryption $true
Write-Host "[+] AllowReversiblePasswordEncryption = TRUE en '$u'."

# 3) CLAVE: la contrasena solo se guarda en claro tras un CAMBIO/RESET POSTERIOR a activar el flag.
Set-ADAccountPassword -Identity $u -Reset -NewPassword (ConvertTo-SecureString $pass -AsPlainText -Force)
Write-Host "[+] Contrasena reseteada -> ahora AD almacena '$pass' de forma reversible."

Write-Host ""
Write-Host "[i] Alternativa por GPO (afecta a TODO el dominio):" -ForegroundColor Cyan
Write-Host "    Computer Configuration\Windows Settings\Security Settings\Account Policies\"
Write-Host "    Password Policy\ 'Store passwords using reversible encryption' = Enabled  ->  gpupdate /force"
Write-Host ""
Write-Host "[i] Verifica el flag (bit 0x80 en userAccountControl):" -ForegroundColor Cyan
Write-Host "    Get-ADUser $u -Properties userAccountControl,AllowReversiblePasswordEncryption | fl sAMAccountName,userAccountControl,AllowReversiblePasswordEncryption"
