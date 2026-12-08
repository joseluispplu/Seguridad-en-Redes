#requires -RunAsAdministrator
# === PoC1: deja la VM como estaba ===
schtasks /delete /tn LabMaintenance /f 2>$null | Out-Null
Remove-Item 'C:\Scripts' -Recurse -Force -ErrorAction SilentlyContinue
net user pwned   /delete 2>$null
net user lowpriv /delete 2>$null
Write-Host "[+] PoC1 limpiada (tarea, carpeta y usuarios borrados)." -ForegroundColor Green
