#requires -RunAsAdministrator
# cleanup.ps1  (DC01, administrador del dominio) -- revertir RemotePotato0: quitar DCSync a empleado1.
param([string]$Usuario = 'empleado1')
Import-Module ActiveDirectory
# --- comun a los scripts de PowerShell: ensena cada comando antes de ejecutarlo ---
function Paso([string]$Letra, [string]$Que, [scriptblock]$Cmd) {
    Write-Host "`n[$Letra] $Que" -ForegroundColor Cyan
    Write-Host ("    PS> " + $Cmd.ToString().Trim()) -ForegroundColor Gray
    $r = Read-Host "    Intro para ejecutarlo, s para saltarlo"
    if ($r -ne 's') { & $Cmd }
}
$raiz = 'AD:' + (Get-ADDomain).DistinguishedName
# DS-Replication-Get-Changes, -Get-Changes-All y -Get-Changes-In-Filtered-Set
$guids = '1131f6aa-9c07-11d1-f79f-00c04fc2dcd2','1131f6ad-9c07-11d1-f79f-00c04fc2dcd2','89e95b76-444d-4c62-991a-0facbeda640c'
Paso 'R1' "Permisos de $Usuario en la raiz del dominio" {
    (Get-Acl $raiz).Access | Where-Object { $_.IdentityReference -like "*\$Usuario" } |
        Format-Table ActiveDirectoryRights, ObjectType, AccessControlType -Auto
}
Paso 'R2' "Quitarle los derechos de replicacion" {
    $acl = Get-Acl $raiz
    $acl.Access | Where-Object { $_.IdentityReference -like "*\$Usuario" -and $guids -contains $_.ObjectType.ToString() } |
        ForEach-Object { [void]$acl.RemoveAccessRule($_) }
    Set-Acl $raiz $acl
    (Get-Acl $raiz).Access | Where-Object { $_.IdentityReference -like "*\$Usuario" } | Measure-Object | Select-Object Count
}
Write-Host "[i] Firma LDAP: dejala como en AD-44. Lo mas limpio: volver a la instantanea AD-44." -ForegroundColor Yellow
