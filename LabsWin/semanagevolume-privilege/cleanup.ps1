#requires -RunAsAdministrator
# === LAB: deja la VM como estaba ===
$ErrorActionPreference = 'SilentlyContinue'

# 1. Revocar SeManageVolumePrivilege a lowpriv
$sid = (New-Object System.Security.Principal.NTAccount('lowpriv')).Translate(
        [System.Security.Principal.SecurityIdentifier]).Value
$cfg = Join-Path $env:TEMP 'secpol_clean.cfg'
secedit /export /cfg $cfg /areas USER_RIGHTS | Out-Null
$lines = Get-Content $cfg
$lines = $lines -replace [regex]::Escape(",*$sid"),'' -replace [regex]::Escape("*$sid,"),'' -replace [regex]::Escape("*$sid"),''
Set-Content -Path $cfg -Value $lines -Encoding Unicode
secedit /configure /db "$env:WINDIR\security\local.sdb" /cfg $cfg /areas USER_RIGHTS | Out-Null
Remove-Item $cfg -Force

# 2. Borrar la DLL hijack. OJO: el exploit cambio el SID de Administradores por el de Usuarios en
#    TODO el volumen; eso no se deshace con icacls (quitar a Users de C:\Windows le quitaria tambien
#    su lectura legitima). La unica vuelta atras fiable es RESTAURAR LA INSTANTANEA de la VM.
# (cargada por el Programador de tareas: no se borra, se mueve; borrala tras reiniciar)
Move-Item 'C:\Windows\WptsExtensions.dll' 'C:\Windows\Temp\WptsExtensions.dll.old' -Force

# 3. Deshacer el resultado del payload de ejemplo y borrar el usuario
net localgroup administradores lowpriv /delete 2>$null
net localgroup Administrators  lowpriv /delete 2>$null
net user lowpriv /delete 2>$null
Write-Host "[+] Privilegio revocado, DLL y usuario borrados." -ForegroundColor Green
Write-Host "[!] Las ACL del volumen siguen cambiadas: RESTAURA LA INSTANTANEA de la VM." -ForegroundColor Red
