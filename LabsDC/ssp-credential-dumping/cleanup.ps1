#requires -RunAsAdministrator
# cleanup.ps1  (DC/host, Admin) — revierte la variante en disco (mimilib SSP).
$ErrorActionPreference = 'SilentlyContinue'
$key = 'HKLM:\SYSTEM\CurrentControlSet\Control\Lsa'
$cur = (Get-ItemProperty -Path $key -Name 'Security Packages').'Security Packages'
if ($cur -contains 'mimilib') {
    Set-ItemProperty -Path $key -Name 'Security Packages' -Value ($cur | Where-Object { $_ -ne 'mimilib' })
    Write-Host "[+] 'mimilib' retirado de Security Packages (efectivo tras reiniciar)."
}
Remove-Item "$env:WINDIR\System32\mimilib.dll" -Force -ErrorAction SilentlyContinue
Remove-Item "$env:WINDIR\System32\kiwissp.log" -Force -ErrorAction SilentlyContinue
Remove-Item "$env:WINDIR\System32\mimilsa.log" -Force -ErrorAction SilentlyContinue
Write-Host "[+] DLL y logs (kiwissp.log/mimilsa.log) eliminados."
Write-Host "[i] La variante en MEMORIA (memssp) desaparece sola al reiniciar el host." -ForegroundColor Cyan
