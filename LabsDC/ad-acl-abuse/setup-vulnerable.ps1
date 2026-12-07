#requires -RunAsAdministrator
# === EJECUTAR EN: DC01 (como Domain Admin) ===
# Abuso de ACLs/DACLs en Active Directory (ACEs peligrosos, estilo BloodHound).
# Crea un atacante 'lowpriv' y varios objetos objetivo, y le concede a lowpriv 5 ACEs MAL
# CONFIGURADOS, uno por cada tecnica:
#   1) ForceChangePassword sobre 'victim'            -> resetear su contrasena
#   2) WriteProperty(member) sobre 'Domain Admins'   -> AddMember (meterse en el grupo) -> DA
#   3) WriteDacl sobre el objeto de DOMINIO          -> auto-concederse DCSync -> hashes del dominio
#   4) GenericAll sobre 'svc_takeover'               -> control total (takeover)
#      WriteOwner sobre 'svc_owner'                  -> hacerse dueno -> reescribir DACL -> takeover
#   5) GenericWrite sobre 'svc_kerb'                 -> fijar un SPN -> Targeted Kerberoast
# Dominio AD de laboratorio AISLADO. Solo educativo.
param(
    [string]$Pass = 'Lab12345!'
)
$ErrorActionPreference = 'Stop'
Import-Module ActiveDirectory
$sec = ConvertTo-SecureString $Pass -AsPlainText -Force

function New-LabUser($name) {
    if (-not (Get-ADUser -Filter "SamAccountName -eq '$name'")) {
        New-ADUser -Name $name -SamAccountName $name -AccountPassword $sec -Enabled $true -PasswordNeverExpires $true
    }
}
function Grant-Ace($TargetDN, $Sid, $Right, [guid]$ObjGuid) {
    $p = "AD:\$TargetDN"; $acl = Get-Acl -Path $p
    if ($ObjGuid -and $ObjGuid -ne [guid]::Empty) {
        $ace = New-Object System.DirectoryServices.ActiveDirectoryAccessRule($Sid, $Right, 'Allow', $ObjGuid)
    } else {
        $ace = New-Object System.DirectoryServices.ActiveDirectoryAccessRule($Sid, $Right, 'Allow')
    }
    $acl.AddAccessRule($ace); Set-Acl -Path $p -AclObject $acl
}

# GUIDs de derechos extendidos / atributos
$G_FORCEPW = [guid]'00299570-246d-11d0-a768-00aa006e0529'   # User-Force-Change-Password
$G_MEMBER  = [guid]'bf9679c0-0de6-11d0-a285-00aa003049e2'   # atributo 'member'
$EMPTY     = [guid]::Empty

# Crear atacante + objetivos
'lowpriv','victim','svc_takeover','svc_owner','svc_kerb' | ForEach-Object { New-LabUser $_ }
$sid = (Get-ADUser -Identity 'lowpriv').SID

$dom   = (Get-ADDomain)
$daDN  = (Get-ADGroup -Identity "$($dom.DomainSID.Value)-512").DistinguishedName   # Domain Admins (RID 512)
$domDN = $dom.DistinguishedName

# 1) ForceChangePassword sobre victim (derecho extendido)
Grant-Ace (Get-ADUser victim).DistinguishedName $sid ([System.DirectoryServices.ActiveDirectoryRights]::ExtendedRight) $G_FORCEPW
# 2) WriteProperty(member) sobre Domain Admins
Grant-Ace $daDN $sid ([System.DirectoryServices.ActiveDirectoryRights]::WriteProperty) $G_MEMBER
# 3) WriteDacl sobre el objeto de dominio
Grant-Ace $domDN $sid ([System.DirectoryServices.ActiveDirectoryRights]::WriteDacl) $EMPTY
# 4) GenericAll sobre svc_takeover  /  WriteOwner sobre svc_owner
Grant-Ace (Get-ADUser svc_takeover).DistinguishedName $sid ([System.DirectoryServices.ActiveDirectoryRights]::GenericAll) $EMPTY
Grant-Ace (Get-ADUser svc_owner).DistinguishedName    $sid ([System.DirectoryServices.ActiveDirectoryRights]::WriteOwner) $EMPTY
# 5) GenericWrite sobre svc_kerb (para fijar SPN -> targeted Kerberoast)
Grant-Ace (Get-ADUser svc_kerb).DistinguishedName $sid ([System.DirectoryServices.ActiveDirectoryRights]::GenericWrite) $EMPTY

Write-Host "`n[+] ACEs concedidos a 'lowpriv' ($Pass):" -ForegroundColor Green
Write-Host "    ForceChangePassword -> victim     ·  WriteProperty(member) -> Domain Admins" -ForegroundColor Yellow
Write-Host "    WriteDacl -> dominio (DCSync)     ·  GenericAll -> svc_takeover  ·  WriteOwner -> svc_owner" -ForegroundColor Yellow
Write-Host "    GenericWrite -> svc_kerb (Kerberoast)" -ForegroundColor Yellow
Write-Host "[i] Como lowpriv: enumerate.ps1 y los exploit-*.ps1. Limpia con cleanup.ps1." -ForegroundColor Cyan
