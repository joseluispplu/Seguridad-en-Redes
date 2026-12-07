# === EJECUTAR EN: el host objetivo (verificar) o desde Kali (ver abajo) ===
# Comprueba si WinRM esta activo y quien puede usarlo.
$ErrorActionPreference = 'SilentlyContinue'

Write-Host "[*] Estado de WinRM (listener y servicio):" -ForegroundColor Cyan
Test-WSMan -ErrorAction SilentlyContinue | Format-List
Get-Service WinRM | Select-Object Name, Status

Write-Host "[*] Puertos WinRM a la escucha:" -ForegroundColor Cyan
Get-NetTCPListener -LocalPort 5985,5986 -ErrorAction SilentlyContinue | Select-Object LocalAddress,LocalPort,State

Write-Host "[*] Miembros de 'Remote Management Users' (pueden entrar sin ser admin):" -ForegroundColor Cyan
Get-LocalGroupMember -Group 'Remote Management Users' -ErrorAction SilentlyContinue | Select-Object Name

Write-Host "[i] Desde Kali:" -ForegroundColor Yellow
Write-Host "      nmap -p 5985,5986 <IP>"
Write-Host "      nxc winrm <IP> -u <user> -p <pass>      # 'Pwn3d!' si tiene shell"
