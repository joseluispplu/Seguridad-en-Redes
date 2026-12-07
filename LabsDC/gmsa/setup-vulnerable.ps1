#requires -RunAsAdministrator
<#
  setup-vulnerable.ps1  (Admin, en el DC)
  Crea una gMSA cuyo derecho de LEER la contrasena gestionada se concede a un grupo que
  contiene a un usuario de BAJO privilegio (lowpriv) -> ese usuario puede recuperar el
  hash NT de la cuenta de servicio. MITRE T1003.006 / abuso de ReadGMSAPassword.
  Solo para dominio de laboratorio AISLADO.
#>
$ErrorActionPreference = 'Stop'
Import-Module ActiveDirectory

$lowpriv = 'lowpriv'            # usuario de bajo privilegio (crealo antes si no existe)
$grp     = 'gMSA_Readers'
$gmsa    = 'svc_gmsa'

# 0) usuario de bajo privilegio de apoyo (si no existe)
if (-not (Get-ADUser -Filter "sAMAccountName -eq '$lowpriv'" -ErrorAction SilentlyContinue)) {
    New-ADUser -Name $lowpriv -SamAccountName $lowpriv -Enabled $true `
               -AccountPassword (ConvertTo-SecureString 'Lab12345!' -AsPlainText -Force)
    Write-Host "[+] Usuario de apoyo '$lowpriv' creado (Lab12345!)."
}

# 1) KDS Root Key: necesaria para gMSA. En produccion hay que esperar 10h;
#    en laboratorio se antedata para poder usarla ya.
if (-not (Get-KdsRootKey -ErrorAction SilentlyContinue)) {
    Add-KdsRootKey -EffectiveTime ((Get-Date).AddHours(-10)) | Out-Null
    Write-Host "[+] KDS Root Key creada (antedatada para el lab)."
}

# 2) grupo cuyos miembros PODRAN leer la contrasena de la gMSA, con lowpriv dentro (LA MALA CONFIG)
if (-not (Get-ADGroup -Filter "Name -eq '$grp'" -ErrorAction SilentlyContinue)) {
    New-ADGroup -Name $grp -GroupScope Global -GroupCategory Security
}
Add-ADGroupMember -Identity $grp -Members $lowpriv -ErrorAction SilentlyContinue

# 3) la gMSA, permitiendo la lectura al grupo anterior
if (-not (Get-ADServiceAccount -Filter "Name -eq '$gmsa'" -ErrorAction SilentlyContinue)) {
    New-ADServiceAccount -Name $gmsa -DNSHostName "$gmsa.lab.local" `
        -PrincipalsAllowedToRetrieveManagedPassword $grp
    Write-Host "[+] gMSA '$gmsa' creada; lectura de la pass concedida a '$grp' (incluye a $lowpriv)."
} else {
    Set-ADServiceAccount -Identity $gmsa -PrincipalsAllowedToRetrieveManagedPassword $grp
    Write-Host "[i] gMSA '$gmsa' ya existia; permiso de lectura re-aplicado a '$grp'."
}
Write-Host "[i] Verifica:  Get-ADServiceAccount $gmsa -Properties PrincipalsAllowedToRetrieveManagedPassword"
