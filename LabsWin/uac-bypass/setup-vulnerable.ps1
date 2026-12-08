#requires -RunAsAdministrator
# === LAB: dejar el sistema en condiciones para practicar BYPASS de UAC ===
# Ejecutar COMO ADMINISTRADOR en una VM de laboratorio AISLADA.
#
# OJO conceptual: un bypass de UAC NO se "instala". Las tecnicas (fodhelper,
# computerdefaults, eventvwr...) abusan de binarios que AUTO-ELEVAN en la
# configuracion POR DEFECTO de UAC, y solo funcionan si la cuenta YA pertenece
# a Administradores (elevan el token filtrado de un admin de Medium IL a High IL).
# Por eso aqui solo: (1) creamos una cuenta admin, (2) ponemos UAC en su nivel
# POR DEFECTO (ni desactivado ni "Notificar siempre"), que es justo lo explotable.
$ErrorActionPreference = 'Stop'

$polkey = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System'

# 1. Cuenta ADMINISTRADORA para practicar (el bypass parte de aqui, Medium IL)
net user labadmin 'Sup3rP@ss123!' /add 2>$null
net localgroup Administradores labadmin /add 2>$null
net localgroup Administrators  labadmin /add 2>$null

# 2. Usuario SIN privilegios (para demostrar que el bypass NO funciona para el)
net user lowpriv 'Lab12345!' /add 2>$null

# 3. UAC en nivel POR DEFECTO (lo que permite las elevaciones silenciosas)
Set-ItemProperty -Path $polkey -Name EnableLUA                 -Value 1   # UAC activado
Set-ItemProperty -Path $polkey -Name ConsentPromptBehaviorAdmin -Value 5  # 'pedir consentimiento para binarios no-Windows' (default)
Set-ItemProperty -Path $polkey -Name PromptOnSecureDesktop     -Value 1   # escritorio seguro (default)

Write-Host "`n[+] UAC en nivel POR DEFECTO (EnableLUA=1, ConsentPromptBehaviorAdmin=5)." -ForegroundColor Green
Write-Host "[i] Inicia sesion como 'labadmin' (Sup3rP@ss123!) -> tendras un proceso Medium IL." -ForegroundColor Yellow
Write-Host "[i] Ejecuta enumerate.ps1 y luego exploit.ps1 (fodhelper/computerdefaults/eventvwr)." -ForegroundColor Yellow
Write-Host "[i] Pruebalo tambien como 'lowpriv': el bypass NO eleva (no es admin)." -ForegroundColor Yellow
Write-Host "[!] Si pones UAC en 'Notificar siempre' (ConsentPromptBehaviorAdmin=2) estos bypass fallan." -ForegroundColor DarkYellow
