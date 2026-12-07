#requires -RunAsAdministrator
# === EJECUTAR EN: DC/CA con AD CS (como Domain Admin) ===
# ESC7: un usuario sin privilegios recibe permisos de gestion sobre la PROPIA CA
# (ManageCA y/o ManageCertificates). Con ManageCA puede habilitar el flag peligroso
# EDITF_ATTRIBUTESUBJECTALTNAME2 (cualquier plantilla pasa a aceptar SAN arbitrario) o
# anadirse como 'officer' y aprobar sus propias peticiones -> cert como Administrator.
# Lab AISLADO con AD CS. Solo educativo.
param([string]$Low='lowpriv',[string]$LowPass='P@ssw0rd123!')
$ErrorActionPreference='Stop'
Import-Module ActiveDirectory
if (-not (Get-ADUser -Filter "sAMAccountName -eq '$Low'" -ErrorAction SilentlyContinue)) {
    New-ADUser -Name $Low -SamAccountName $Low -Enabled $true `
        -AccountPassword (ConvertTo-SecureString $LowPass -AsPlainText -Force) -PasswordNeverExpires $true
    Write-Host "[+] Usuario $Low / $LowPass creado." -ForegroundColor Green
}
Write-Host "[i] Concede a '$Low' el rol ManageCA sobre la CA (GUI: certsrv > CA > Propiedades > Seguridad)" -ForegroundColor Yellow
Write-Host "    o por linea de comandos (reinicia el servicio certsvc despues):" -ForegroundColor Yellow
Write-Host "      certipy ca -ca <NombreCA> -add-officer $Low -u DA@dom -p pass -dc-ip <DC>" -ForegroundColor Gray
Write-Host "    (o ajusta el Security Descriptor de la CA con certsrv / PSPKI Set-CertificationAuthorityAcl)" -ForegroundColor Gray
Write-Host "[i] Condicion ESC7 lista: '$Low' con ManageCA/ManageCertificates." -ForegroundColor Yellow
