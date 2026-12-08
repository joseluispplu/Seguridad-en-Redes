#requires -RunAsAdministrator
# === LAB: deja la VM como estaba ===
sc.exe stop   WeakSvc 2>$null | Out-Null
sc.exe delete WeakSvc 2>$null | Out-Null
net user pwned   /delete 2>$null
net user lowpriv /delete 2>$null
Write-Host "[+] Laboratorio limpiado." -ForegroundColor Green
