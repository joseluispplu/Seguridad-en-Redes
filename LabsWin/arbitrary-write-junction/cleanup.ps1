#requires -RunAsAdministrator
# === LAB: deja la VM como estaba ===
$ErrorActionPreference = 'SilentlyContinue'
Unregister-ScheduledTask -TaskName 'CorpPlantillas' -Confirm:$false
# Primero la union, con rmdir: Remove-Item -Recurse de PowerShell 5.1 la seguiria y borraria System32
cmd /c rmdir C:\Apps\Destino
cmd /c rmdir /s /q C:\Apps
# El Programador de tareas tiene la DLL cargada (y la vuelve a cargar en cada arranque): no se puede
# borrar, pero si MOVER. Fuera de System32 ya no se carga; se borra tras reiniciar.
Move-Item 'C:\Windows\System32\WptsExtensions.dll' 'C:\Windows\Temp\WptsExtensions.dll.old' -Force
if (Test-Path 'C:\Windows\Temp\WptsExtensions.dll.old') {
    Write-Host "[i] DLL movida a C:\Windows\Temp\WptsExtensions.dll.old: borrala tras reiniciar." -ForegroundColor Yellow }
Remove-LocalGroupMember -SID 'S-1-5-32-544' -Member lowpriv
net user lowpriv /delete 2>$null
Write-Host "[+] Laboratorio limpiado (tarea, union, C:\Apps, DLL y usuario)." -ForegroundColor Green
