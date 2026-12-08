#requires -RunAsAdministrator
# === LAB: deja la VM como estaba ===
sc.exe stop   WeakRegSvc 2>$null | Out-Null
sc.exe delete WeakRegSvc 2>$null | Out-Null
Remove-Item 'C:\Program Files\WeakReg Service' -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item 'C:\Users\Public\Common.exe' -Force -ErrorAction SilentlyContinue
net user pwned   /delete 2>$null
net user lowpriv /delete 2>$null
Write-Host "[+] Laboratorio limpiado." -ForegroundColor Green
