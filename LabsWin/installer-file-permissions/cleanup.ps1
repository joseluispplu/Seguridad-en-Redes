#requires -RunAsAdministrator
# === LAB: deja la VM como estaba ===
schtasks /delete /tn MyUpdater /f 2>$null | Out-Null
Remove-Item 'C:\Program Files\MyUpdater' -Recurse -Force -ErrorAction SilentlyContinue
net user pwned   /delete 2>$null
net user lowpriv /delete 2>$null
Write-Host "[+] Laboratorio limpiado." -ForegroundColor Green
