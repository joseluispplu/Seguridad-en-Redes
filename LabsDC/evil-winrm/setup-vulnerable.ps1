#requires -RunAsAdministrator
<#
  setup-vulnerable.ps1  (Admin, en el HOST OBJETIVO Windows)
  Habilita WinRM (PSRP) y mete a un usuario de BAJO privilegio en "Remote Management Users",
  de modo que pueda obtener una shell remota con Evil-WinRM sin ser administrador.
  MITRE T1021.006 (Remote Services: WinRM). Solo para host de laboratorio AISLADO.
#>
$ErrorActionPreference = 'Stop'

$u = 'winrmuser'

# 1) habilitar WinRM / PowerShell Remoting (escucha en 5985)
Enable-PSRemoting -Force | Out-Null
Write-Host "[+] WinRM habilitado (PSRemoting, puerto 5985)."

# 2) usuario local de bajo privilegio (o usa uno de dominio existente)
if (-not (Get-LocalUser -Name $u -ErrorAction SilentlyContinue)) {
    New-LocalUser -Name $u -Password (ConvertTo-SecureString 'Lab12345!' -AsPlainText -Force) `
                  -AccountNeverExpires -PasswordNeverExpires | Out-Null
    Write-Host "[+] Usuario local '$u' creado (Lab12345!)."
}

# 3) LA MALA CONFIG: meterlo en 'Remote Management Users' -> puede usar WinRM sin ser admin
Add-LocalGroupMember -Group 'Remote Management Users' -Member $u -ErrorAction SilentlyContinue
Write-Host "[+] '$u' anadido a 'Remote Management Users' -> acceso por Evil-WinRM."
Write-Host "[i] (Para PtH necesitaras el hash NT de una cuenta con acceso; p. ej. admin local)." -ForegroundColor Cyan
