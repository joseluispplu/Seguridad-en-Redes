#requires -RunAsAdministrator
# === LAB: Boot / Logon Autostart Execution (MITRE T1547.001) ===
# Ejecutar COMO ADMINISTRADOR en una VM de laboratorio aislada. Solo educativo.
# Vuln: una entrada de autoarranque (HKLM\...\Run) apunta a un SCRIPT en una carpeta ESCRIBIBLE por
# usuarios normales. Un usuario sin privilegios reescribe el script; cuando un usuario PRIVILEGIADO
# inicia sesion, el script se ejecuta EN SU CONTEXTO -> escalada (y persistencia).
$ErrorActionPreference = 'Stop'
$dir = 'C:\Scripts'
$bat = "$dir\autostart.bat"

# 1. Script de autoarranque benigno
New-Item -ItemType Directory -Force -Path $dir | Out-Null
Set-Content -Path $bat -Value '@echo off' -Encoding Ascii

# 2. Entrada de autoarranque a nivel MAQUINA (corre al iniciar sesion cualquier usuario, en su contexto)
New-ItemProperty -Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run' `
    -Name 'LabAutostart' -Value $bat -PropertyType String -Force | Out-Null

# 3. LA MALA CONFIG: carpeta/script escribible por usuarios normales (BUILTIN\Users)
icacls $dir /grant "*S-1-5-32-545:(OI)(CI)(M)" | Out-Null

# 4. Usuario sin privilegios
net user lowpriv 'Lab12345!' /add 2>$null | Out-Null

Write-Host "`n[+] Autoarranque HKLM\...\Run\LabAutostart -> $bat" -ForegroundColor Green
Write-Host "[+] Carpeta $dir escribible por Users (la mala config). lowpriv creado." -ForegroundColor Green
Write-Host "[i] Como lowpriv: enumerate.ps1 (marca autoarranques escribibles) y exploit.ps1." -ForegroundColor Yellow
Write-Host "[i] Disparo: cuando un usuario PRIVILEGIADO inicie sesion, el .bat corre en su contexto." -ForegroundColor Yellow
