# === LAB: InstallerFileTakeOver: es vulnerable esta VM? (como 'lowpriv') ===
$ErrorActionPreference = 'SilentlyContinue'
$v = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
Write-Host "[*] Build $($v.CurrentBuild).$($v.UBR) (vulnerable si es anterior al parche de diciembre de 2021)" -ForegroundColor Cyan
$q = sc.exe qc MicrosoftEdgeElevationService
$q | Select-String 'BINARY_PATH_NAME|SERVICE_START_NAME'
$bin = (($q | Select-String 'BINARY_PATH_NAME') -replace '.*:\s*','').Trim().Trim('"')
if ($bin) { Write-Host "`n[*] DACL de $bin (ahora NO debes tener (F)):" -ForegroundColor Cyan; icacls $bin }
Write-Host "[i] Servicio de SYSTEM, arrancable por cualquiera, con binario en Program Files -> exploit.ps1" -ForegroundColor Yellow
