#requires -RunAsAdministrator
# === EJECUTAR EN: DC01 (como Domain Admin) ===
# Revierte el lab: desenlaza y borra la GPO y el usuario. (Borra tambien la tarea inyectada.)
param(
    [string]$User = 'lowpriv',
    [string]$Gpo  = 'VulnGPO'
)
$ErrorActionPreference = 'SilentlyContinue'
Import-Module ActiveDirectory
Import-Module GroupPolicy

$domDN = (Get-ADDomain).DistinguishedName
Remove-GPLink -Name $Gpo -Target $domDN -Confirm:$false
Remove-GPO    -Name $Gpo -Confirm:$false

# Por si el payload metio a lowpriv en administradores locales del propio DC
net localgroup administrators $User /del 2>$null
Remove-ADUser -Identity $User -Confirm:$false

Write-Host "[+] GPO '$Gpo' desenlazada y borrada; usuario '$User' eliminado." -ForegroundColor Green
Write-Host "[!] DEFENSA: nadie sin privilegios debe tener Edit sobre GPOs enlazadas." -ForegroundColor Red
Write-Host "[i] Auditar permisos de GPO (Get-GPPermission), cambios en SYSVOL y tareas inmediatas." -ForegroundColor Yellow
