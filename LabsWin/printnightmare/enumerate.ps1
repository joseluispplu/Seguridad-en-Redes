# === LAB: comprobar PrintNightmare (como 'lowpriv') ===
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "[*] Estado del Print Spooler (debe estar Running):" -ForegroundColor Cyan
Get-Service Spooler | Select-Object Name, Status, StartType | Format-Table -Auto

Write-Host "[*] Point-and-Print (la mala config que habilita el abuso sin elevacion):" -ForegroundColor Cyan
reg query "HKLM\SOFTWARE\Policies\Microsoft\Windows NT\Printers\PointAndPrint" 2>$null
$np = (Get-ItemProperty -Path 'HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\Printers\PointAndPrint' -Name 'NoWarningNoElevationOnInstall' -EA SilentlyContinue).NoWarningNoElevationOnInstall
if ($np -eq 1) {
    Write-Host "[+] NoWarningNoElevationOnInstall=1 -> un usuario normal puede instalar drivers sin prompt." -ForegroundColor Green
} else {
    Write-Host "[i] Sin esa clave aun puede ser explotable por RpcAddPrinterDriverEx (segun parche)." -ForegroundColor Yellow
}
Write-Host "[i] Si el Spooler esta activo -> exploit.ps1." -ForegroundColor Yellow
