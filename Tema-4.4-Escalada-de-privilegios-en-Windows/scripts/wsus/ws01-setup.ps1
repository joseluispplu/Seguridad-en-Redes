# ws01-setup.ps1 — Configura el cliente Windows Update de WS01 para usar el WSUS del
# lab POR IP (evita depender del DNS, que da problemas durante el MITM). PowerShell ELEVADA.
param([string]$WsusUrl = "http://10.0.2.5:8530")
$ErrorActionPreference = "Stop"
$wu = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate"; $au = "$wu\AU"
New-Item -Path $wu -Force | Out-Null; New-Item -Path $au -Force | Out-Null
New-ItemProperty -Path $wu -Name WUServer       -Value $WsusUrl -PropertyType String -Force | Out-Null
New-ItemProperty -Path $wu -Name WUStatusServer -Value $WsusUrl -PropertyType String -Force | Out-Null
New-ItemProperty -Path $au -Name UseWUServer    -Value 1        -PropertyType DWord  -Force | Out-Null
Get-ItemProperty $wu | Select-Object WUServer, WUStatusServer
Get-ItemProperty $au | Select-Object UseWUServer
Stop-Service wuauserv,usosvc,bits -Force -ErrorAction SilentlyContinue
Remove-Item C:\Windows\SoftwareDistribution -Recurse -Force -ErrorAction SilentlyContinue
Start-Service bits,wuauserv
Write-Host "[+] WS01 listo. Siguiente: ws01-run-attack.ps1"
