#requires -RunAsAdministrator
# === LAB: Autologon credentials (contrasena en claro en el registro) ===
# Ejecutar COMO ADMINISTRADOR en una VM de laboratorio aislada.
# El inicio de sesion automatico guarda usuario y contrasena EN CLARO en Winlogon,
# legibles por cualquier usuario.
$ErrorActionPreference = 'Stop'

$key = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon'

# 1. Cuenta de ADMINISTRADOR cuyas credenciales se 'guardan' en autologon
net user labadmin 'Sup3rP@ss123!' /add 2>$null
net localgroup Administradores labadmin /add 2>$null
net localgroup Administrators  labadmin /add 2>$null

# 2. Usuario sin privilegios de practica
net user lowpriv 'Lab12345!' /add 2>$null

# 3. Configurar autologon con la contrasena EN CLARO
Set-ItemProperty -Path $key -Name AutoAdminLogon   -Value '1'
Set-ItemProperty -Path $key -Name DefaultUserName  -Value 'labadmin'
Set-ItemProperty -Path $key -Name DefaultPassword  -Value 'Sup3rP@ss123!'
Set-ItemProperty -Path $key -Name DefaultDomainName -Value $env:COMPUTERNAME

Write-Host "`n[+] Autologon configurado con credenciales en claro (labadmin)." -ForegroundColor Green
Write-Host "[i] Inicia sesion como 'lowpriv' (Lab12345!) y ejecuta enumerate.ps1 / exploit.ps1" -ForegroundColor Yellow
