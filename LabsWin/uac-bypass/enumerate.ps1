# === ENUMERAR: ¿se puede hacer bypass de UAC en esta sesion? ===
# Ejecutar como el usuario que quieras evaluar (idealmente 'labadmin').
# Tres condiciones: (1) UAC activado pero NO en 'Notificar siempre',
# (2) la cuenta es administradora, (3) el proceso corre en Medium IL (token filtrado).
$ErrorActionPreference = 'SilentlyContinue'

$polkey = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System'
$p = Get-ItemProperty -Path $polkey
Write-Host "[*] EnableLUA=$($p.EnableLUA)  ConsentPromptBehaviorAdmin=$($p.ConsentPromptBehaviorAdmin)  PromptOnSecureDesktop=$($p.PromptOnSecureDesktop)`n" -ForegroundColor Cyan

# 1. Nivel de UAC
$uacOk = $false
if ($p.EnableLUA -ne 1) {
    Write-Host "[i] UAC DESACTIVADO: ya corres elevado, no hay 'bypass' que hacer." -ForegroundColor Yellow
} elseif ($p.ConsentPromptBehaviorAdmin -eq 2) {
    Write-Host "[-] UAC en 'Notificar siempre': los bypass auto-elevables NO funcionan." -ForegroundColor Red
} else {
    Write-Host "[+] UAC en nivel por defecto -> los binarios auto-elevables son abusables." -ForegroundColor Green
    $uacOk = $true
}

# 2. ¿Es la cuenta administradora?
$wi = [Security.Principal.WindowsIdentity]::GetCurrent()
$wp = New-Object Security.Principal.WindowsPrincipal($wi)
$isAdminAcct = $wi.Groups.Value -contains 'S-1-5-32-544' -or (net localgroup Administradores) -match $env:USERNAME -or (net localgroup Administrators) -match $env:USERNAME
if ($isAdminAcct) { Write-Host "[+] La cuenta '$env:USERNAME' pertenece a Administradores." -ForegroundColor Green }
else              { Write-Host "[-] '$env:USERNAME' NO es administrador: el bypass de UAC no aplica (necesitarias otra via)." -ForegroundColor Red }

# 3. Integridad actual del proceso
$elevated = $wp.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if ($elevated) { Write-Host "[i] Este proceso YA esta en High Integrity (elevado)." -ForegroundColor Yellow }
else           { Write-Host "[+] Este proceso esta en Medium Integrity (token filtrado): punto de partida del bypass." -ForegroundColor Green }

# 4. ¿Existe la tarea SilentCleanup? (tecnica alternativa, primitivo distinto)
$sc = schtasks /Query /TN '\Microsoft\Windows\DiskCleanup\SilentCleanup' 2>$null
if ($sc) { Write-Host "[+] Tarea 'SilentCleanup' presente -> tambien aplicable 'exploit.ps1 -Technique silentcleanup'." -ForegroundColor Green }

Write-Host "`n[i] Equivalente/automatico:  UACMe (akagi.exe), winPEAS (UAC level), PrivescCheck." -ForegroundColor Yellow
if ($uacOk -and $isAdminAcct -and -not $elevated) {
    Write-Host "[+] VULNERABLE: ejecuta exploit.ps1 (fodhelper por defecto, o -Technique silentcleanup)." -ForegroundColor Green
}
