# ws01-teardown.ps1 — Revierte en WS01 los cambios del ejercicio. PowerShell ELEVADA.
param([string]$Group = "Administradores", [string]$User = "CORP\empleado1", [switch]$RemoveWsusConfig)
net localgroup $Group $User /delete 2>$null
if ($RemoveWsusConfig) {
  $wu = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate"
  Remove-ItemProperty -Path $wu      -Name WUServer       -ErrorAction SilentlyContinue
  Remove-ItemProperty -Path $wu      -Name WUStatusServer -ErrorAction SilentlyContinue
  Remove-ItemProperty -Path "$wu\AU" -Name UseWUServer    -ErrorAction SilentlyContinue
  Stop-Service wuauserv -Force -ErrorAction SilentlyContinue
  Remove-Item C:\Windows\SoftwareDistribution -Recurse -Force -ErrorAction SilentlyContinue
  Start-Service wuauserv
}
Write-Host "[+] WS01 revertido."; net localgroup $Group
