#requires -RunAsAdministrator
# === LAB: deja la VM como estaba ===
$ErrorActionPreference = 'SilentlyContinue'

# 1. Borrar los ficheros plantados
Remove-Item 'C:\Windows\Panther\Unattend.xml'        -Force -ErrorAction SilentlyContinue
Remove-Item 'C:\Users\Public\Transcripts'  -Recurse  -Force -ErrorAction SilentlyContinue
Remove-Item 'C:\Apps\WebApp'               -Recurse  -Force -ErrorAction SilentlyContinue
Remove-Item 'C:\Users\Public\passwords-old.txt'      -Force -ErrorAction SilentlyContinue

# 2. Borrar la clave del registro
Remove-Item 'HKLM:\SOFTWARE\LabApp' -Recurse -Force -ErrorAction SilentlyContinue

# 3. Borrar la tarea y los usuarios del laboratorio
schtasks /delete /tn LabPwHunt /f 2>$null | Out-Null
net user pwned    /delete 2>$null
net user labadmin /delete 2>$null
net user lowpriv  /delete 2>$null

Write-Host "[+] Laboratorio limpiado." -ForegroundColor Green
