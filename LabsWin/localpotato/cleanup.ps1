#requires -RunAsAdministrator
<#
  cleanup.ps1  (Admin)  — deshace el laboratorio LocalPotato + DLL Hijacking.
  Lo ideal es ademas restaurar el snapshot de la VM (CVE-2023-21746 esta sin parchear).
#>
$ErrorActionPreference = 'SilentlyContinue'

sc.exe stop  PrivSvc | Out-Null
sc.exe delete PrivSvc | Out-Null

Remove-Item -Recurse -Force 'C:\PrivSvc' -ErrorAction SilentlyContinue

net user pwned /delete | Out-Null

Write-Host "[+] Limpieza completada: servicio PrivSvc, C:\PrivSvc y usuario 'pwned' eliminados."
Write-Host "[i] Recomendado: restaurar el snapshot de la VM y/o aplicar el parche de CVE-2023-21746."
