#requires -RunAsAdministrator
# === EJECUTAR EN: DC01 (como Domain Admin) ===
# Revierte el lab y aplica la defensa real contra Golden Tickets.
param([string]$User = 'lowpriv')
$ErrorActionPreference = 'SilentlyContinue'
Import-Module ActiveDirectory

# 1. Borrar artefactos del lab
Remove-Item 'C:\DA-Only' -Recurse -Force
Remove-ADUser -Identity $User -Confirm:$false

Write-Host "[+] Lab limpiado ('$User' y C:\DA-Only borrados)." -ForegroundColor Green
Write-Host "[!] DEFENSA: un Golden Ticket sigue siendo valido hasta que se rota krbtgt DOS veces." -ForegroundColor Red
Write-Host "[i] Rotacion (espera ~10 h o replicacion entre las dos):" -ForegroundColor Yellow
Write-Host "      Reset-ADServiceAccountPassword no aplica a krbtgt; usa el script oficial de MS" -ForegroundColor Gray
Write-Host "      'Reset-KrbtgtKeyInteractive.ps1' o cambia 2 veces la pass de krbtgt." -ForegroundColor Gray
