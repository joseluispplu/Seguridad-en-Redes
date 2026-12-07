#requires -RunAsAdministrator
# cleanup.ps1  (Admin, host objetivo) — saca al usuario del grupo y lo elimina.
$ErrorActionPreference = 'SilentlyContinue'
$u = 'winrmuser'
Remove-LocalGroupMember -Group 'Remote Management Users' -Member $u
Remove-LocalUser -Name $u
Write-Host "[+] '$u' retirado de 'Remote Management Users' y eliminado."
Write-Host "[i] Si quieres apagar WinRM del todo:  Disable-PSRemoting -Force ; Stop-Service WinRM" -ForegroundColor Cyan
