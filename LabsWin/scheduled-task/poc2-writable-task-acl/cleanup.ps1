#requires -RunAsAdministrator
# === PoC2: deja la VM como estaba ===
schtasks /delete /tn LabMaintenance2 /f 2>$null | Out-Null
net user pwned   /delete 2>$null
net user lowpriv /delete 2>$null
Write-Host "[+] PoC2 limpiada (tarea y usuarios borrados)." -ForegroundColor Green
