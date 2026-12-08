#requires -RunAsAdministrator
# === LAB: servicio con permisos DEBILES en su clave de registro ===
# Ejecutar COMO ADMINISTRADOR en una VM de laboratorio aislada.
$ErrorActionPreference = 'Stop'

$svcName = 'WeakRegSvc'
$base    = 'C:\Program Files\WeakReg Service'
$realBin = Join-Path $base 'service.exe'
$regPS   = "HKLM:\SYSTEM\CurrentControlSet\Services\$svcName"

# 1. Binario "legitimo" de relleno y servicio con ImagePath BIEN entrecomillado
#    (aqui la vuln NO es la ruta: es la DACL de la clave de registro)
New-Item -ItemType Directory -Path $base -Force | Out-Null
Copy-Item 'C:\Windows\System32\cmd.exe' $realBin -Force
New-Service -Name $svcName -BinaryPathName "`"$realBin`"" -StartupType Automatic -DisplayName "Weak Registry Service" | Out-Null

# 2. DEBILITAR la DACL de la clave del servicio: 'Usuarios' -> Control total
$acl  = Get-Acl $regPS
$sid  = New-Object System.Security.Principal.SecurityIdentifier('S-1-5-32-545')  # BUILTIN\Users (multi-idioma)
$rule = New-Object System.Security.AccessControl.RegistryAccessRule($sid,'FullControl','ContainerInherit','None','Allow')
$acl.AddAccessRule($rule)
Set-Acl -Path $regPS -AclObject $acl

# 3. (OPCIONAL) Permitir que un usuario normal ARRANQUE/PARE el servicio
#    (si no, el disparo se hace reiniciando la VM: el servicio es 'auto')
$sd = (sc.exe sdshow $svcName | Where-Object { $_ -match '^D:' })
if ($sd) {
    $newSd = $sd -replace '^(D:[^S]*)', '$1(A;;RPWP;;;AU)'
    sc.exe sdset $svcName "$newSd" | Out-Null
}

# 4. (OPCIONAL) Usuario sin privilegios para practicar
net user lowpriv 'Lab12345!' /add 2>$null

Write-Host "`n[+] Servicio '$svcName' creado con DACL debil en su clave de registro." -ForegroundColor Green
Write-Host "[+] ImagePath actual:" -ForegroundColor Green
(Get-ItemProperty $regPS).ImagePath
Write-Host "[+] Permisos de la clave (busca 'Users'/'Usuarios' con FullControl):" -ForegroundColor Green
(Get-Acl $regPS).Access | Where-Object { $_.IdentityReference -match 'Users|Usuarios|S-1-5-32-545' } |
    Format-Table IdentityReference, RegistryRights, AccessControlType -Auto
Write-Host "[i] Inicia sesion como 'lowpriv' (Lab12345!) y ejecuta exploit.ps1" -ForegroundColor Yellow
