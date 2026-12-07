#requires -RunAsAdministrator
# === EJECUTAR EN: DC/CA con AD CS (como Domain Admin) ===
# ESC2: plantilla con EKU "Any Purpose" (OID 2.5.29.37.0) -o sin EKU- y enroll para usuarios
# sin privilegios. A diferencia de ESC1, NO se elige el sujeto: el cert sale a tu nombre, PERO
# al valer para CUALQUIER proposito incluye "Certificate Request Agent" -> lo usas como AGENTE
# DE INSCRIPCION para pedir un cert "on behalf of" el Administrator (camino tipo ESC3).
# Lab AISLADO con AD CS (Enterprise CA). Solo educativo.
param(
    [string]$Low      = 'lowpriv',
    [string]$LowPass  = 'P@ssw0rd123!',
    [string]$Template = 'ESC2Vuln'
)
$ErrorActionPreference = 'Stop'
Import-Module ActiveDirectory

if (-not (Get-ADUser -Filter "sAMAccountName -eq '$Low'" -ErrorAction SilentlyContinue)) {
    New-ADUser -Name $Low -SamAccountName $Low -Enabled $true `
        -AccountPassword (ConvertTo-SecureString $LowPass -AsPlainText -Force) -PasswordNeverExpires $true
    Write-Host "[+] Usuario $Low / $LowPass creado." -ForegroundColor Green
}

$cfg  = (Get-ADRootDSE).configurationNamingContext
$cont = "CN=Certificate Templates,CN=Public Key Services,CN=Services,$cfg"
$src  = "CN=User,$cont"
$dst  = "CN=$Template,$cont"

if (-not (Get-ADObject -Identity $dst -ErrorAction SilentlyContinue)) {
    $u = Get-ADObject -Identity $src -Properties *
    New-ADObject -Name $Template -Type 'pKICertificateTemplate' -Path $cont -OtherAttributes @{
        'flags'                = $u.flags
        'pKIDefaultKeySpec'    = $u.pKIDefaultKeySpec
        'pKIKeyUsage'          = $u.pKIKeyUsage
        'pKIMaxIssuingDepth'   = $u.pKIMaxIssuingDepth
        'pKIExpirationPeriod'  = $u.pKIExpirationPeriod
        'pKIOverlapPeriod'     = $u.pKIOverlapPeriod
        'pKIDefaultCSPs'       = $u.pKIDefaultCSPs
    }
    Write-Host "[+] Plantilla $Template creada (duplicada de 'User')." -ForegroundColor Green
}

# Condicion ESC2: EKU = Any Purpose (2.5.29.37.0). SIN ENROLLEE_SUPPLIES_SUBJECT (sujeto del AD).
Set-ADObject -Identity $dst -Replace @{
    'pKIExtendedKeyUsage'                  = '2.5.29.37.0'
    'msPKI-Certificate-Application-Policy'  = '2.5.29.37.0'
    'msPKI-Certificate-Name-Flag'          = 0            # NO enrollee-supplies-subject (eso seria ESC1)
    'msPKI-Enrollment-Flag'                = 0            # sin aprobacion del manager
    'msPKI-RA-Signature'                   = 0
    'msPKI-Template-Schema-Version'         = 1
    'revision'                             = 100
}

# Enroll para lowpriv
$sid = (Get-ADUser $Low).SID
$enroll = [GUID]'0e10c968-78fb-11d2-90d4-00c04f79dc55'
$acl = Get-Acl "AD:$dst"
$acl.AddAccessRule((New-Object System.DirectoryServices.ActiveDirectoryAccessRule(
    $sid,[System.DirectoryServices.ActiveDirectoryRights]::ExtendedRight,
    [System.Security.AccessControl.AccessControlType]::Allow,$enroll)))
Set-Acl "AD:$dst" $acl

certutil -SetCATemplates "+$Template" | Out-Null
Write-Host "[+] '$Template' publicada con EKU Any Purpose + enroll a $Low (condicion ESC2)." -ForegroundColor Green
Write-Host "[i] Verifica:  certipy find -u $Low@<dom> -p '$LowPass' -dc-ip <DC> -vulnerable  (marca ESC2)" -ForegroundColor Yellow
