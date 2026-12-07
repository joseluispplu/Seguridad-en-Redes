#requires -RunAsAdministrator
# === EJECUTAR EN: DC01 (como Domain Admin) ===
# Borra las cuentas de equipo creadas por el ataque y el usuario de practicas.
param(
    [string]$LowPriv = 'lowpriv',
    [string]$EvilPC  = 'EVILPC'
)
$ErrorActionPreference = 'SilentlyContinue'
Import-Module ActiveDirectory

# OJO: borrar SOLO la cuenta de equipo del atacante (EVILPC). NUNCA borrar por el nombre del DC,
# porque la cuenta legitima del DC tambien se llama asi.
$c = Get-ADComputer -Filter "Name -eq '$EvilPC'"
if ($c) { Remove-ADComputer -Identity $c -Confirm:$false }

# Si el ataque quedo a medias, puede haber una cuenta de EQUIPO renombrada al nombre del DC
# DISTINTA de la real. Revisa manualmente y borra solo el objeto espurio:
#   Get-ADComputer -Filter * | Where-Object { $_.Name -eq 'DC01' } | Select DistinguishedName, Created

Remove-ADUser -Identity $LowPriv -Confirm:$false

Write-Host "[+] Limpiado: cuenta de equipo del ataque ($EvilPC`$) y '$LowPriv' borrados." -ForegroundColor Green
Write-Host "[i] ms-DS-MachineAccountQuota se deja en 10 (default). Para MITIGAR noPac: ponlo a 0 y PARCHEA el DC." -ForegroundColor Yellow
Write-Host "[i] Si usaste tickets, considera reiniciar para limpiar la cache Kerberos." -ForegroundColor Yellow
