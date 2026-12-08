# === ENUMERAR (PoC2): confirmar SeImpersonate en 'lowpriv' ===
# Ejecutar como 'lowpriv' (tras reabrir sesion).
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "[*] Contexto:" -ForegroundColor Cyan; whoami
Write-Host "`n[*] Privilegios:" -ForegroundColor Cyan
$priv = whoami /priv
$priv | Select-String 'SeImpersonate|SeAssignPrimaryToken'
if ($priv -match 'SeImpersonatePrivilege') { Write-Host "[+] SeImpersonate presente -> Potato viable. Ejecuta exploit.ps1." -ForegroundColor Green }
else { Write-Host "[-] No aparece SeImpersonate. Entraste por WinRM? (en consola UAC lo filtra)" -ForegroundColor Red }

$sp = Get-Service Spooler
Write-Host ("`n[*] Spooler: {0} / {1}  ->  {2}" -f $sp.Status,$sp.StartType, $(if($sp.Status -eq 'Running'){'PrintSpoofer'}else{'GodPotato'})) -ForegroundColor Cyan
Write-Host "[i] Automatico: winPEAS (Token privileges) / PrivescCheck." -ForegroundColor Yellow
