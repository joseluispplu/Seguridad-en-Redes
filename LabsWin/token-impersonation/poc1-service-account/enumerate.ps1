# === ENUMERAR (PoC1): ¿hay foothold de cuenta de servicio + SeImpersonate? ===
# Ejecutar como 'lowpriv' (para ver el vector) y/o dentro del shell de NETWORK SERVICE
# (para confirmar el privilegio que habilita el Potato).
$ErrorActionPreference = 'SilentlyContinue'

Write-Host "[*] Contexto actual:" -ForegroundColor Cyan
whoami
Write-Host "`n[*] Privilegios (busca SeImpersonatePrivilege / SeAssignPrimaryTokenPrivilege):" -ForegroundColor Cyan
$priv = whoami /priv
$priv | Select-String 'SeImpersonate|SeAssignPrimaryToken'
if ($priv -match 'SeImpersonatePrivilege') {
    Write-Host "[+] SeImpersonatePrivilege presente -> Potato viable desde este contexto." -ForegroundColor Green
} else {
    Write-Host "[-] Sin SeImpersonate aqui. Consigue primero shell como la cuenta de servicio (exploit.ps1)." -ForegroundColor Red
}

Write-Host "`n[*] Vector de foothold (tarea/servicio como cuenta de servicio con datos escribibles):" -ForegroundColor Cyan
$dir = 'C:\SvcData'
if (Test-Path $dir) {
    icacls $dir | Select-String 'Usuarios|Users|S-1-5-32-545'
    schtasks /query /tn VulnAppSvc /fo LIST /v 2>$null | Select-String 'Tarea|TaskName|Ejecutar como|Run As User'
    Write-Host "[+] Si C:\SvcData es escribible (M) y la tarea corre como NETWORK SERVICE -> inyectable." -ForegroundColor Green
}

Write-Host "`n[*] Spooler (decide PrintSpoofer vs GodPotato):" -ForegroundColor Cyan
$sp = Get-Service Spooler
Write-Host ("    Spooler: {0} / {1}" -f $sp.Status, $sp.StartType)
if ($sp.Status -eq 'Running') { Write-Host "[i] Spooler activo -> PrintSpoofer." -ForegroundColor Yellow }
else { Write-Host "[i] Spooler parado/deshabilitado -> GodPotato." -ForegroundColor Yellow }

Write-Host "`n[i] Automatico: winPEAS (Token privileges), PrivescCheck." -ForegroundColor Yellow
