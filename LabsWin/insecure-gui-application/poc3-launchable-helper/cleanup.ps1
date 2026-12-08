#requires -RunAsAdministrator
# === LAB: deja la VM como estaba (PoC3) ===
schtasks /end    /tn LAB_GUI_Helper 2>$null | Out-Null
schtasks /delete /tn LAB_GUI_Helper /f 2>$null | Out-Null
Get-Process powershell -ErrorAction SilentlyContinue |
    Where-Object { $_.MainWindowTitle -like '*Visor de logs corporativo*' } |
    Stop-Process -Force -ErrorAction SilentlyContinue
net user lowpriv /delete 2>$null
Write-Host "[+] Laboratorio (PoC3) limpiado." -ForegroundColor Green
