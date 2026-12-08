#requires -RunAsAdministrator
# === PoC3: deja la VM como estaba ===
schtasks /delete /tn LabMaintenance3 /f 2>$null | Out-Null
Remove-Item 'C:\LabBin' -Recurse -Force -ErrorAction SilentlyContinue
net user pwned   /delete 2>$null
net user lowpriv /delete 2>$null
Write-Host "[+] PoC3 limpiada (tarea, C:\LabBin y usuarios borrados)." -ForegroundColor Green
