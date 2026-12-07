# === EJECUTAR EN: el host del DC o un miembro (como el usuario sospechoso) ===
# Comprueba si SOY (o quien sea) miembro de DnsAdmins y localiza el servicio DNS a abusar.
$ErrorActionPreference = 'SilentlyContinue'

Write-Host "[*] ¿Pertenezco a DnsAdmins? (mis grupos):" -ForegroundColor Cyan
whoami /groups | Select-String -Pattern 'DnsAdmins'
if (-not (whoami /groups | Select-String 'DnsAdmins')) {
    Write-Host "    (no aparece DnsAdmins en mi token)" -ForegroundColor DarkGray
}

Write-Host "`n[*] Miembros del grupo DnsAdmins:" -ForegroundColor Cyan
try { Get-ADGroupMember -Identity 'DnsAdmins' | Select-Object Name, SamAccountName | Format-Table -Auto }
catch { net group DnsAdmins /domain }

Write-Host "[*] Servidor DNS / servicio a abusar (corre como SYSTEM en el DC):" -ForegroundColor Cyan
sc.exe qc dns | Select-String 'SERVICE_START_NAME|BINARY_PATH_NAME'
Get-Service dns | Select-Object Name, Status, StartType | Format-Table -Auto

Write-Host "`n[i] Si soy DnsAdmins: puedo fijar ServerLevelPluginDll y reiniciar el DNS -> SYSTEM en el DC." -ForegroundColor Yellow
Write-Host "[i] Sigue con exploit.ps1." -ForegroundColor Yellow
