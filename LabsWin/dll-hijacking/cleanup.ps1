#requires -RunAsAdministrator
# === LAB: deja la VM como estaba ===
sc.exe stop   DllHijackSvc 2>$null | Out-Null
sc.exe delete DllHijackSvc 2>$null | Out-Null
Remove-Item 'C:\DllSvc' -Recurse -Force -ErrorAction SilentlyContinue
net user pwned   /delete 2>$null
net user lowpriv /delete 2>$null
Write-Host "[+] Laboratorio limpiado." -ForegroundColor Green
