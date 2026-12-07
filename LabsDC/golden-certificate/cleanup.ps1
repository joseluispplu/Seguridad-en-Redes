#requires -RunAsAdministrator
# === EJECUTAR EN: DC/CA (como Domain Admin) ===
# No hay "cleanup" simple: un Golden Certificate forjado es valido hasta su expiracion.
$ErrorActionPreference='SilentlyContinue'
Remove-Item 'C:\ca-backup' -Recurse -Force
Write-Host "[+] Backups locales de la CA borrados." -ForegroundColor Green
Write-Host "[!] DEFENSA: si la clave de la CA se vio comprometida hay que RENOVAR la CA (nueva clave)" -ForegroundColor Red
Write-Host "    y revocar/reemitir; proteger la clave con HSM; auditar backups de la CA." -ForegroundColor Red
