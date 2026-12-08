#requires -RunAsAdministrator
# === LAB: deja la VM como estaba ===
$ErrorActionPreference = 'SilentlyContinue'

# Quitar la politica en HKLM
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\Installer" /v AlwaysInstallElevated /f 2>$null | Out-Null

# Quitar la politica en el HKCU de lowpriv
reg load "HKU\LAB" "C:\Users\lowpriv\NTUSER.DAT" 2>$null | Out-Null
if ($LASTEXITCODE -eq 0) {
    reg delete "HKU\LAB\SOFTWARE\Policies\Microsoft\Windows\Installer" /v AlwaysInstallElevated /f 2>$null | Out-Null
    reg unload "HKU\LAB" | Out-Null
}

Remove-Item (Join-Path $PSScriptRoot 'evil.msi') -Force 2>$null
net user pwned   /delete 2>$null
net user lowpriv /delete 2>$null
Write-Host "[+] Laboratorio limpiado." -ForegroundColor Green
