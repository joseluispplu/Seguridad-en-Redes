#requires -RunAsAdministrator
# === LAB: deja la VM como estaba ===
$ErrorActionPreference = 'SilentlyContinue'

# Borrar la credencial del vault de lowpriv (tarea como lowpriv) — best effort
$bat = 'C:\Windows\Temp\delcred.bat'
@"
@echo off
cmdkey /delete:"Domain:interactive=%COMPUTERNAME%\labadmin"
"@ | Set-Content -Path $bat -Encoding ASCII
$runAt = (Get-Date).AddMinutes(1).ToString('HH:mm')
schtasks /create /tn DelCred /tr "cmd /c $bat" /sc once /st $runAt /ru lowpriv /rp 'Lab12345!' /f 2>$null | Out-Null
schtasks /run /tn DelCred 2>$null | Out-Null
Start-Sleep -Seconds 4
schtasks /delete /tn DelCred /f 2>$null | Out-Null
Remove-Item $bat -Force -ErrorAction SilentlyContinue

# Borrar usuarios (al borrar lowpriv tambien desaparece su vault)
net user pwned    /delete 2>$null
net user labadmin /delete 2>$null
net user lowpriv  /delete 2>$null
Write-Host "[+] Laboratorio limpiado." -ForegroundColor Green
