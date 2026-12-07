#requires -RunAsAdministrator
# === EJECUTAR EN: DC01 (como Domain Admin) ===
# GPO Abuse: si un usuario sin privilegios puede EDITAR una GPO enlazada a una OU/dominio,
# puede inyectar una "Immediate Scheduled Task" que se ejecuta como SYSTEM en TODAS las
# maquinas afectadas -> p.ej. anadirse a administradores locales o al dominio.
# Aqui creamos 'VulnGPO', la enlazamos al dominio y damos a lowpriv permiso de edicion.
# Dominio AD de laboratorio AISLADO. Solo educativo.
param(
    [string]$User = 'lowpriv',
    [string]$Pass = 'P@ssw0rd123!',
    [string]$Gpo  = 'VulnGPO'
)
$ErrorActionPreference = 'Stop'
Import-Module ActiveDirectory
Import-Module GroupPolicy

if (-not (Get-ADUser -Filter "sAMAccountName -eq '$User'" -ErrorAction SilentlyContinue)) {
    New-ADUser -Name $User -SamAccountName $User -Enabled $true `
        -AccountPassword (ConvertTo-SecureString $Pass -AsPlainText -Force) -PasswordNeverExpires $true
    Write-Host "[+] Usuario $User / $Pass creado." -ForegroundColor Green
}

# 1. Crear la GPO y enlazarla al dominio
if (-not (Get-GPO -Name $Gpo -ErrorAction SilentlyContinue)) { New-GPO -Name $Gpo | Out-Null }
$domDN = (Get-ADDomain).DistinguishedName
New-GPLink -Name $Gpo -Target $domDN -ErrorAction SilentlyContinue | Out-Null

# 2. La mala config: dar a lowpriv permiso de EDICION sobre la GPO
Set-GPPermission -Name $Gpo -TargetName $User -TargetType User `
    -PermissionLevel GpoEditDeleteModifySecurity -Replace | Out-Null

Write-Host "[+] '$User' puede EDITAR la GPO '$Gpo' (enlazada al dominio)." -ForegroundColor Green
Write-Host "[i] Verifica:  Get-GPPermission -Name $Gpo -All  /  PowerView Get-DomainGPO -Identity $Gpo" -ForegroundColor Yellow
Write-Host "[i] Ejecuta exploit (SharpGPOAbuse o pygpoabuse) como '$User'." -ForegroundColor Yellow
