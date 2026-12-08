#requires -RunAsAdministrator
# === LAB: PrintNightmare (CVE-2021-34527 / CVE-2021-1675) ===
# Ejecutar COMO ADMINISTRADOR en una VM de laboratorio aislada. Solo educativo.
# Vuln: el servicio Print Spooler (corre como SYSTEM) permite a un usuario normal AÑADIR un driver
# de impresora (RpcAddPrinterDriverEx); el spooler CARGA la DLL del driver -> ejecucion como SYSTEM.
# Point-and-Print mal configurado (sin aviso / sin elevacion) reactiva el abuso incluso parcheado.
$ErrorActionPreference = 'Stop'

# 1. Asegurar el Print Spooler activo
Set-Service -Name Spooler -StartupType Automatic
Start-Service -Name Spooler -ErrorAction SilentlyContinue

# 2. RECREAR la mala configuracion Point-and-Print (no aviso / no elevacion al instalar drivers)
$k = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\Printers\PointAndPrint'
New-Item -Path $k -Force | Out-Null
New-ItemProperty -Path $k -Name 'NoWarningNoElevationOnInstall' -PropertyType DWord -Value 1 -Force | Out-Null
New-ItemProperty -Path $k -Name 'UpdatePromptSettings'         -PropertyType DWord -Value 2 -Force | Out-Null
# Desde agosto de 2021 (KB5005033) solo los administradores instalan drivers aunque lo anterior este a 1,
# salvo que se desactive explicitamente esta restriccion:
New-ItemProperty -Path $k -Name 'RestrictDriverInstallationToAdministrators' -PropertyType DWord -Value 0 -Force | Out-Null

# 3. Usuario sin privilegios
net user lowpriv 'Lab12345!' /add 2>$null | Out-Null

Write-Host "`n[+] Print Spooler ACTIVO + Point-and-Print sin aviso/elevacion." -ForegroundColor Green
Write-Host "[+] lowpriv / Lab12345! creado." -ForegroundColor Green
Get-Service Spooler | Select-Object Name, Status, StartType | Format-Table -Auto
Write-Host "[i] Como lowpriv: enumerate.ps1 y exploit.ps1 (Invoke-Nightmare local o CVE-2021-1675.py remoto)." -ForegroundColor Yellow
