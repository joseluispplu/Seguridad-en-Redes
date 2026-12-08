#requires -RunAsAdministrator
# === LAB: deja la VM como estaba ===
$ErrorActionPreference = 'SilentlyContinue'

# 1. Borrar las claves HKCU de secuestro (por si quedo alguna) — para CADA usuario cargado
Remove-Item 'HKCU:\Software\Classes\ms-settings' -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item 'HKCU:\Software\Classes\mscfile'     -Recurse -Force -ErrorAction SilentlyContinue

# 1b. Restaurar la variable de entorno 'windir' (tecnica silentcleanup) por si quedo secuestrada
[Environment]::SetEnvironmentVariable('windir', $null, 'User')
reg delete 'HKCU\Environment' /v windir /f 2>$null | Out-Null

# 2. Restaurar UAC a su nivel por defecto (no lo dejamos tocado)
$polkey = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System'
Set-ItemProperty -Path $polkey -Name EnableLUA                 -Value 1
Set-ItemProperty -Path $polkey -Name ConsentPromptBehaviorAdmin -Value 5
Set-ItemProperty -Path $polkey -Name PromptOnSecureDesktop     -Value 1

# 3. Borrar prueba y usuarios del laboratorio
Remove-Item 'C:\Windows\Temp\uac_proof.txt' -Force -ErrorAction SilentlyContinue
net user pwned    /delete 2>$null
net user labadmin /delete 2>$null
net user lowpriv  /delete 2>$null

Write-Host "[+] Laboratorio limpiado (UAC restaurado a nivel por defecto)." -ForegroundColor Green
