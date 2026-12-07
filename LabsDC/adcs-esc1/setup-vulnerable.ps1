#requires -RunAsAdministrator
# === EJECUTAR EN: DC/CA con AD CS (como Domain Admin) ===
# Crea una plantilla de certificado vulnerable a ESC1: cliente puede ELEGIR EL SUJETO
# (ENROLLEE_SUPPLIES_SUBJECT) + EKU de autenticacion de cliente + enroll para usuarios sin
# privilegios + sin aprobacion del manager. Asi un lowpriv pide un cert "como Administrator".
# Lab AISLADO con AD CS (Enterprise CA). Solo educativo.
param(
    [string]$Low      = 'lowpriv',
    [string]$LowPass  = 'P@ssw0rd123!',
    [string]$Template = 'ESC1Vuln'
)
$ErrorActionPreference = 'Stop'
Import-Module ActiveDirectory

# 0. Usuario sin privilegios
if (-not (Get-ADUser -Filter "sAMAccountName -eq '$Low'" -ErrorAction SilentlyContinue)) {
    New-ADUser -Name $Low -SamAccountName $Low -Enabled $true `
        -AccountPassword (ConvertTo-SecureString $LowPass -AsPlainText -Force) -PasswordNeverExpires $true
    Write-Host "[+] Usuario $Low / $LowPass creado." -ForegroundColor Green
}

$cfg   = (Get-ADRootDSE).configurationNamingContext
$cont  = "CN=Certificate Templates,CN=Public Key Services,CN=Services,$cfg"
$srcDN = "CN=User,$cont"
$dstDN = "CN=$Template,$cont"

# 1. Duplicar la plantilla 'User' como base
if (Get-ADObject -Identity $dstDN -ErrorAction SilentlyContinue) {
    Write-Host "[i] La plantilla $Template ya existe; se reconfigura." -ForegroundColor Yellow
} else {
    $src = Get-ADObject -Identity $srcDN -Properties *
    $attrs = @{
        'flags'                          = $src.flags
        'pKIDefaultKeySpec'              = $src.pKIDefaultKeySpec
        'pKIKeyUsage'                    = $src.pKIKeyUsage
        'pKIMaxIssuingDepth'             = $src.pKIMaxIssuingDepth
        'pKICriticalExtensions'          = $src.pKICriticalExtensions
        'pKIExpirationPeriod'            = $src.pKIExpirationPeriod
        'pKIOverlapPeriod'               = $src.pKIOverlapPeriod
        'pKIDefaultCSPs'                 = $src.pKIDefaultCSPs
        'msPKI-Cert-Template-OID'        = ((Get-ADDomain).DomainSID.Value)  # placeholder, se regenera por la CA
        'msPKI-Certificate-Application-Policy' = '1.3.6.1.5.5.7.3.2'         # Client Authentication
        'pKIExtendedKeyUsage'            = '1.3.6.1.5.5.7.3.2'
    }
    New-ADObject -Name $Template -Type 'pKICertificateTemplate' -Path $cont -OtherAttributes $attrs
    Write-Host "[+] Plantilla $Template creada (duplicada de 'User')." -ForegroundColor Green
}

# 2. Marcar la condicion ESC1: ENROLLEE_SUPPLIES_SUBJECT (0x1) + sin aprobacion + sin firmas RA
Set-ADObject -Identity $dstDN -Replace @{
    'msPKI-Certificate-Name-Flag' = 1            # 0x00000001 ENROLLEE_SUPPLIES_SUBJECT
    'msPKI-Enrollment-Flag'       = 0            # sin CT_FLAG_PEND_ALL_REQUESTS (sin aprobacion del manager)
    'msPKI-RA-Signature'          = 0            # no requiere firmas de autorizacion
    'msPKI-Template-Schema-Version'= 1
    'revision'                    = 100
}

# 3. Conceder Enroll a lowpriv sobre la plantilla
$sid = (Get-ADUser $Low).SID
$enroll = [GUID]'0e10c968-78fb-11d2-90d4-00c04f79dc55'   # Certificate-Enrollment extended right
$acl = Get-Acl "AD:$dstDN"
$acl.AddAccessRule((New-Object System.DirectoryServices.ActiveDirectoryAccessRule(
    $sid,[System.DirectoryServices.ActiveDirectoryRights]::ExtendedRight,
    [System.Security.AccessControl.AccessControlType]::Allow,$enroll)))
Set-Acl "AD:$dstDN" $acl

# 4. Publicar la plantilla en la CA
$ca = (certutil -dump | Select-String 'Nombre de configuracion|Config' ) 2>$null
certutil -SetCATemplates "+$Template" | Out-Null
Write-Host "[+] Plantilla '$Template' publicada y enroll concedido a $Low (condicion ESC1)." -ForegroundColor Green
Write-Host "[i] Verifica:  certipy find -u $Low@<dom> -p '$LowPass' -dc-ip <DC> -vulnerable" -ForegroundColor Yellow
