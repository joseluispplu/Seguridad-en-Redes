#requires -RunAsAdministrator
# === LAB: deja la VM como estaba ===
$ErrorActionPreference = 'SilentlyContinue'

$key = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon'

# 1. Quitar el autologon y borrar la contrasena en claro
Set-ItemProperty -Path $key -Name AutoAdminLogon -Value '0'
Remove-ItemProperty -Path $key -Name DefaultPassword  -ErrorAction SilentlyContinue
Remove-ItemProperty -Path $key -Name DefaultUserName  -ErrorAction SilentlyContinue
Remove-ItemProperty -Path $key -Name DefaultDomainName -ErrorAction SilentlyContinue

# 2. Borrar la tarea y los usuarios del laboratorio
schtasks /delete /tn LabAutoPwn /f 2>$null | Out-Null
net user pwned    /delete 2>$null
net user labadmin /delete 2>$null
net user lowpriv  /delete 2>$null

Write-Host "[+] Laboratorio limpiado." -ForegroundColor Green
