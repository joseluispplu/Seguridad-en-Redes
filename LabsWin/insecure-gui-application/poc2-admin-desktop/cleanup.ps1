#requires -RunAsAdministrator
# === LAB: deja la VM como estaba (PoC2) ===
# Cerrar el visor abierto (por titulo de ventana) y borrar usuarios del lab.
Get-Process powershell -ErrorAction SilentlyContinue |
    Where-Object { $_.MainWindowTitle -like '*Visor de logs corporativo*' } |
    Stop-Process -Force -ErrorAction SilentlyContinue
net user pwned   /delete 2>$null
net user lowpriv /delete 2>$null
Write-Host "[+] Laboratorio (PoC2) limpiado." -ForegroundColor Green
