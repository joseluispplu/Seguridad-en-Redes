#requires -RunAsAdministrator
# === EJECUTAR EN: DC01 (como Domain Admin) ===
# Shadow Credentials: si controlas la escritura (GenericWrite/GenericAll) sobre un objeto,
# puedes anadir una clave en su atributo msDS-KeyCredentialLink. Con esa clave pides un TGT
# por PKINIT y, via UnPAC-the-hash, recuperas su hash NT -> sin tocar su contrasena.
# Aqui: lowpriv recibe GenericWrite sobre la cuenta 'victima'. Lab AISLADO. Solo educativo.
param(
    [string]$Low      = 'lowpriv',
    [string]$LowPass  = 'P@ssw0rd123!',
    [string]$Victim   = 'victima',
    [string]$VictimPass = 'V1ctim@Pass!'
)
$ErrorActionPreference = 'Stop'
Import-Module ActiveDirectory

foreach ($u in @(@($Low,$LowPass),@($Victim,$VictimPass))) {
    if (-not (Get-ADUser -Filter "sAMAccountName -eq '$($u[0])'" -ErrorAction SilentlyContinue)) {
        New-ADUser -Name $u[0] -SamAccountName $u[0] -Enabled $true `
            -AccountPassword (ConvertTo-SecureString $u[1] -AsPlainText -Force) -PasswordNeverExpires $true
        Write-Host "[+] Usuario $($u[0]) / $($u[1]) creado." -ForegroundColor Green
    }
}

# Conceder GenericWrite a lowpriv sobre 'victima' (permite escribir msDS-KeyCredentialLink)
$victimDN = (Get-ADUser $Victim).DistinguishedName
$sid = (Get-ADUser $Low).SID
$acl = Get-Acl "AD:$victimDN"
$acl.AddAccessRule((New-Object System.DirectoryServices.ActiveDirectoryAccessRule(
    $sid,[System.DirectoryServices.ActiveDirectoryRights]::GenericWrite,
    [System.Security.AccessControl.AccessControlType]::Allow)))
Set-Acl "AD:$victimDN" $acl

Write-Host "[+] '$Low' tiene GenericWrite sobre '$Victim' (puede sembrar Shadow Credentials)." -ForegroundColor Green
Write-Host "[i] Requiere AD CS / PKINIT operativo en el dominio para UnPAC-the-hash." -ForegroundColor Yellow
Write-Host "[i] Ejecuta exploit.sh en Kali con las credenciales de '$Low'." -ForegroundColor Yellow
