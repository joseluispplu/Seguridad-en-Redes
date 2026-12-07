#requires -RunAsAdministrator
# === EJECUTAR EN: DC01 (como Domain Admin) ===
# Monta DOS escenarios de delegacion en un dominio AD de laboratorio AISLADO:
#   A) CONSTRAINED + protocol transition: cuenta 'svc_web' con msDS-AllowedToDelegateTo -> CIFS/DC01.
#      Si comprometes svc_web, S4U te deja suplantar a cualquier usuario contra CIFS/DC01.
#   B) RBCD end-to-end: equipo objetivo 'WEB01$' + se concede a 'lowpriv' GenericWrite SOBRE el.
#      Ese ACE es el "paso 0" del ataque (lo que permite escribir el RBCD). Enlaza con
#      'Abuso de ACLs/DACLs en AD'.
# Solo educativo.
param(
    [string]$Svc      = 'svc_web',
    [string]$SvcPass  = 'Sup3rP@ss123!',
    [string]$DelegSpn = 'CIFS/DC01.LAB.local',
    [string]$LowPriv  = 'lowpriv',
    [string]$LowPass  = 'Lab12345!',
    [string]$Target   = 'WEB01'
)
$ErrorActionPreference = 'Stop'
Import-Module ActiveDirectory

# ============================================================
# A) CONSTRAINED DELEGATION (S4U2Self + S4U2Proxy)
# ============================================================
$sec = ConvertTo-SecureString $SvcPass -AsPlainText -Force
if (-not (Get-ADUser -Filter "SamAccountName -eq '$Svc'")) {
    New-ADUser -Name $Svc -SamAccountName $Svc -AccountPassword $sec -Enabled $true -PasswordNeverExpires $true
}
Set-ADUser -Identity $Svc -ServicePrincipalNames @{Add='HTTP/web01.LAB.local'} 2>$null
Set-ADUser -Identity $Svc -Add @{'msDS-AllowedToDelegateTo'=$DelegSpn}
Set-ADAccountControl -Identity $Svc -TrustedToAuthForDelegation $true   # protocol transition

$u = Get-ADUser -Identity $Svc -Properties msDS-AllowedToDelegateTo, TrustedToAuthForDelegation
Write-Host "`n[A] Constrained delegation configurada en '$Svc':" -ForegroundColor Green
Write-Host ("    msDS-AllowedToDelegateTo   = {0}" -f ($u.'msDS-AllowedToDelegateTo' -join ', ')) -ForegroundColor Yellow
Write-Host ("    TrustedToAuthForDelegation = {0}  (protocol transition)" -f $u.TrustedToAuthForDelegation) -ForegroundColor Yellow

# ============================================================
# B) RBCD: equipo objetivo + GenericWrite para 'lowpriv' (el ACE abusable = paso 0)
# ============================================================
# Usuario atacante de practicas
if (-not (Get-ADUser -Filter "SamAccountName -eq '$LowPriv'")) {
    New-ADUser -Name $LowPriv -SamAccountName $LowPriv `
        -AccountPassword (ConvertTo-SecureString $LowPass -AsPlainText -Force) `
        -Enabled $true -PasswordNeverExpires $true
}
# Equipo objetivo. DOS MODOS segun -Target:
#   - SINTETICO (por defecto): se crea WEB01$; basta para escribir el RBCD y emitir el TGS S4U (klist).
#   - MIEMBRO REAL: si pasas -Target con el nombre de un equipo que YA existe, NO se recrea (se reutiliza)
#     y, tras el S4U, 'dir \\TARGET\C$' da acceso REAL impersonando Administrador.
if (-not (Get-ADComputer -Filter "Name -eq '$Target'")) {
    New-ADComputer -Name $Target -Enabled $true `
        -ServicePrincipalNames "CIFS/$Target.LAB.local", "HOST/$Target.LAB.local"
}
# Conceder GenericWrite sobre el equipo objetivo a 'lowpriv' (la MISCONFIGURACION / ACL abusable)
$comp = Get-ADComputer -Identity $Target
$dn   = "AD:\$($comp.DistinguishedName)"
$sid  = (Get-ADUser -Identity $LowPriv).SID
$acl  = Get-Acl -Path $dn
$ace  = New-Object System.DirectoryServices.ActiveDirectoryAccessRule(
            $sid,
            [System.DirectoryServices.ActiveDirectoryRights]::GenericWrite,
            [System.Security.AccessControl.AccessControlType]::Allow)
$acl.AddAccessRule($ace)
Set-Acl -Path $dn -AclObject $acl

Write-Host "`n[B] RBCD preparado:" -ForegroundColor Green
Write-Host "    Equipo objetivo : $Target`$  (SPN CIFS/$Target.LAB.local)" -ForegroundColor Yellow
Write-Host "    ACE concedido   : '$LowPriv' tiene GenericWrite sobre $Target`$  => puede escribir el RBCD" -ForegroundColor Yellow

Write-Host "`n[i] Constrained: el alumno parte de haber comprometido '$Svc'." -ForegroundColor Cyan
Write-Host "    Hash RC4/NTLM de la pass:  Rubeus.exe hash /password:$SvcPass  (o mimikatz)." -ForegroundColor Cyan
Write-Host "[i] RBCD: el alumno actua como '$LowPriv' ($LowPass), que tiene GenericWrite sobre $Target`$." -ForegroundColor Cyan
Write-Host "[i] Sigue con enumerate.ps1, luego exploit-constrained.ps1 / exploit-rbcd.ps1." -ForegroundColor Cyan
