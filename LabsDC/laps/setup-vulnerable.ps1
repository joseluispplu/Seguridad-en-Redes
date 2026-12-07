#requires -RunAsAdministrator
<#
  setup-vulnerable.ps1  (Admin, en el DC)
  Monta el escenario de abuso de LAPS (Legacy): un usuario de bajo privilegio con permiso
  para LEER 'ms-Mcs-AdmPwd' de un equipo -> recupera la contrasena de admin local EN CLARO.
  MITRE T1003 (Credential Dumping). Solo para dominio de laboratorio AISLADO.

  Requiere Legacy LAPS instalado en el DC (modulo AdmPwd.PS con el esquema extendido).
  Si no lo tienes:  msiexec /i LAPS.x64.msi ADDLOCAL=Management.PS,Management.ADMX
                    Import-Module AdmPwd.PS ; Update-AdmPwdADSchema
#>
$ErrorActionPreference = 'Stop'
Import-Module ActiveDirectory

$reader = 'lapsreader'
$ou     = 'LAB_LAPS'
$comp   = 'LAPSCLIENT'          # equipo sintetico (objeto de AD) para la demo
$demoPw = 'Lab-LAPS-Demo!2024'  # valor sembrado para que la PoC devuelva algo

# 0) usuario lector de bajo privilegio
if (-not (Get-ADUser -Filter "sAMAccountName -eq '$reader'" -ErrorAction SilentlyContinue)) {
    New-ADUser -Name $reader -SamAccountName $reader -Enabled $true `
               -AccountPassword (ConvertTo-SecureString 'Lab12345!' -AsPlainText -Force)
    Write-Host "[+] Usuario lector '$reader' creado (Lab12345!)."
}

# 1) OU + equipo sintetico
$domDN = (Get-ADDomain).DistinguishedName
if (-not (Get-ADOrganizationalUnit -Filter "Name -eq '$ou'" -ErrorAction SilentlyContinue)) {
    New-ADOrganizationalUnit -Name $ou -Path $domDN -ProtectedFromAccidentalDeletion $false
}
$ouDN = "OU=$ou,$domDN"
if (-not (Get-ADComputer -Filter "Name -eq '$comp'" -ErrorAction SilentlyContinue)) {
    New-ADComputer -Name $comp -SAMAccountName "$comp`$" -Path $ouDN -Enabled $true
    Write-Host "[+] Equipo sintetico '$comp`$' creado en OU=$ou."
}

# 2) permisos LAPS (requiere el modulo AdmPwd.PS de Legacy LAPS)
if (Get-Module -ListAvailable -Name AdmPwd.PS) {
    Import-Module AdmPwd.PS
    Set-AdmPwdComputerSelfPermission -OrgUnit $ouDN | Out-Null
    Set-AdmPwdReadPasswordPermission -OrgUnit $ouDN -AllowedPrincipals $reader | Out-Null
    Write-Host "[+] Concedido a '$reader' el derecho de LEER ms-Mcs-AdmPwd en OU=$ou."
    # sembrar un valor para que enumerate/exploit devuelvan algo sin necesidad del CSE en un cliente real
    try {
        Set-ADComputer -Identity "$comp`$" -Replace @{ 'ms-Mcs-AdmPwd' = $demoPw }
        Write-Host "[+] Valor de demo sembrado en ms-Mcs-AdmPwd de '$comp`$' -> '$demoPw'."
    } catch { Write-Warning "No se pudo sembrar ms-Mcs-AdmPwd: $($_.Exception.Message)" }
} else {
    Write-Warning "Modulo AdmPwd.PS NO encontrado. Instala Legacy LAPS y extiende el esquema:"
    Write-Warning "  Import-Module AdmPwd.PS ; Update-AdmPwdADSchema"
    Write-Warning "  (o adapta el lab a Windows LAPS: atributo msLAPS-Password)."
}
Write-Host "[i] Verifica:  Get-ADComputer $comp -Properties ms-Mcs-AdmPwd | fl Name,ms-Mcs-AdmPwd"
