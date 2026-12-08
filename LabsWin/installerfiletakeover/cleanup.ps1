#requires -RunAsAdministrator
# === LAB: InstallerFileTakeOver: limpieza ===
# El exploit sustituye elevation_service.exe de Edge y cambia su DACL: lo fiable es VOLVER A LA INSTANTANEA.
$ErrorActionPreference = 'SilentlyContinue'
Remove-LocalGroupMember -SID 'S-1-5-32-544' -Member lowpriv
net user lowpriv /delete 2>$null
Write-Host "[+] Usuario borrado. Restaura la instantanea de la VM (o reinstala Edge) para recuperar el binario." -ForegroundColor Yellow
