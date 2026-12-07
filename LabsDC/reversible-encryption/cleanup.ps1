#requires -RunAsAdministrator
# cleanup.ps1  (Admin, DC) — revierte la mala configuracion y elimina el usuario del lab.
Import-Module ActiveDirectory -ErrorAction SilentlyContinue

$u = 'reversible'
# 1) desactivar el cifrado reversible (por si se reutiliza la cuenta)
Set-ADUser -Identity $u -AllowReversiblePasswordEncryption $false -ErrorAction SilentlyContinue
# 2) eliminar el usuario
Remove-ADUser -Identity $u -Confirm:$false -ErrorAction SilentlyContinue
Write-Host "[+] Cifrado reversible desactivado y usuario '$u' eliminado."
Write-Host "[i] Si lo activaste por GPO: pon 'Store passwords using reversible encryption' = Disabled y gpupdate /force." -ForegroundColor Cyan
