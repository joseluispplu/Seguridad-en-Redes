#requires -RunAsAdministrator
# === EJECUTAR EN: DC01 (como Domain Admin) ===
# La skeleton key vive SOLO en la memoria del LSASS: la unica forma fiable de quitarla es
# REINICIAR el DC. Este script borra la cuenta de prueba y ofrece reiniciar.
param([string]$Victim='victima')
$ErrorActionPreference='SilentlyContinue'
Import-Module ActiveDirectory
Remove-ADUser -Identity $Victim -Confirm:$false
Write-Host "[+] Cuenta de prueba '$Victim' borrada." -ForegroundColor Green
Write-Host "[!] La skeleton key SIGUE en memoria hasta reiniciar el DC." -ForegroundColor Red
$r = Read-Host "Reiniciar el DC ahora para eliminarla? (s/N)"
if ($r -eq 's') { Restart-Computer -Force }
else { Write-Host "[i] Reinicia manualmente cuando puedas:  Restart-Computer -Force" -ForegroundColor Yellow }
Write-Host "[!] DEFENSA: activa LSA Protection (RunAsPPL=1) y Credential Guard -> impiden el parcheo." -ForegroundColor Red
