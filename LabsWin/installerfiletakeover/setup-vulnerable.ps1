#requires -RunAsAdministrator
# === LAB: InstallerFileTakeOver: comprobar precondiciones (no hay nada que "configurar") ===
# VM AISLADA. HAZ UNA INSTANTANEA ANTES: el exploit sustituye un binario de Edge.
$ErrorActionPreference = 'Stop'
$v = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
Write-Host "[*] Version: $($v.CurrentBuild).$($v.UBR)" -ForegroundColor Cyan
if ($v.UBR -ge 1415) { Write-Host "[!] UBR >= 1415: probablemente tiene el parche de diciembre de 2021." -ForegroundColor Yellow }
$s = Get-Service MicrosoftEdgeElevationService -ErrorAction SilentlyContinue
if (-not $s) { Write-Host "[!] No esta MicrosoftEdgeElevationService: instala Edge." -ForegroundColor Red }
else { sc.exe qc MicrosoftEdgeElevationService | Select-String 'BINARY_PATH_NAME|SERVICE_START_NAME' }
net user lowpriv 'Lab12345!' /add 2>$null | Out-Null
Write-Host "[i] Como 'lowpriv': enumerate.ps1 y exploit.ps1 (InstallerFileTakeOver.exe, lo compilas tu)." -ForegroundColor Yellow
