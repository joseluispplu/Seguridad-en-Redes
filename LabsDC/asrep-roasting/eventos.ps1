#requires -RunAsAdministrator
# eventos.ps1  (DC01, administrador) -- paso E: el 4768 de empleado2.
Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4768} -MaxEvents 10 |
    Where-Object Message -match 'empleado2' | Select-Object TimeCreated, Message | Format-List
Write-Host '[i] Fijate en "Tipo de autenticacion previa: 0" (sin preautenticacion) y el cifrado 0x17 (RC4).'
