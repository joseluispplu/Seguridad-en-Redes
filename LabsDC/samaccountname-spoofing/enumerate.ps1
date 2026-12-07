# === EJECUTAR EN: un miembro del dominio (como 'lowpriv') ===
# Comprueba las precondiciones de noPac: MachineAccountQuota>0 y localiza el/los DC
# (cuyo nombre se usara para la colision de sAMAccountName).
$ErrorActionPreference = 'SilentlyContinue'
Import-Module ActiveDirectory

$dn  = (Get-ADDomain).DistinguishedName
$maq = (Get-ADObject $dn -Properties 'ms-DS-MachineAccountQuota').'ms-DS-MachineAccountQuota'
Write-Host "[*] ms-DS-MachineAccountQuota = $maq" -ForegroundColor Cyan
if ($maq -gt 0) {
    Write-Host "[+] Puedo crear cuentas de equipo (requisito de noPac)." -ForegroundColor Green
} else {
    Write-Host "[-] MAQ=0: la variante estandar de noPac no aplica." -ForegroundColor Red
}

Write-Host "`n[*] Controladores de dominio (su nombre es el objetivo de la colision):" -ForegroundColor Cyan
Get-ADDomainController -Filter * | Select-Object Name, HostName, Domain | Format-Table -Auto

Write-Host "[i] Scan de vulnerabilidad (herramienta externa):" -ForegroundColor Yellow
Write-Host "      noPac.py -dc-ip <IP_DC> DOMINIO/lowpriv:'Lab12345!' -dc-host <DC>   (dice si el DC es vulnerable)" -ForegroundColor Yellow
Write-Host "[i] Sigue con exploit.ps1." -ForegroundColor Yellow
