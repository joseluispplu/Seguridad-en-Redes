#requires -RunAsAdministrator
# === LAB: Password Hunting (credenciales olvidadas por la maquina) ===
# Ejecutar COMO ADMINISTRADOR en una VM de laboratorio AISLADA. Solo educativo.
# "Planta" credenciales de una cuenta ADMIN (labadmin) en las ubicaciones clasicas
# donde un atacante las busca: unattend.xml, historial de PowerShell, ficheros de
# configuracion, ficheros con 'password' en el nombre y el registro de Windows.
$ErrorActionPreference = 'Stop'
$PASS = 'Sup3rP@ss123!'

# 1. Cuenta ADMIN cuyas credenciales se 'olvidan' por la maquina, y usuario de practica
net user labadmin $PASS /add 2>$null
net localgroup Administradores labadmin /add 2>$null
net localgroup Administrators  labadmin /add 2>$null
net user lowpriv 'Lab12345!' /add 2>$null

# 2. Unattend.xml (instalacion desatendida) — el clasico
$panther = 'C:\Windows\Panther'
New-Item -ItemType Directory -Force -Path $panther | Out-Null
@"
<?xml version="1.0" encoding="utf-8"?>
<unattend xmlns="urn:schemas-microsoft-com:unattend">
  <settings pass="oobeSystem">
    <component name="Microsoft-Windows-Shell-Setup">
      <AutoLogon>
        <Password><Value>$PASS</Value><PlainText>true</PlainText></Password>
        <Enabled>true</Enabled>
        <Username>labadmin</Username>
      </AutoLogon>
      <UserAccounts>
        <AdministratorPassword><Value>$PASS</Value><PlainText>true</PlainText></AdministratorPassword>
      </UserAccounts>
    </component>
  </settings>
</unattend>
"@ | Set-Content -Path "$panther\Unattend.xml" -Encoding UTF8

# 3. Historial de consola de PowerShell (PSReadLine) — legible por cualquiera en Public
$pub = 'C:\Users\Public\Transcripts'
New-Item -ItemType Directory -Force -Path $pub | Out-Null
@"
Get-Process
net use \\FILESRV\backup /user:labadmin $PASS
`$cred = New-Object System.Management.Automation.PSCredential('labadmin', (ConvertTo-SecureString '$PASS' -AsPlainText -Force))
cls
"@ | Set-Content -Path "$pub\ConsoleHost_history.txt" -Encoding UTF8

# 4. Fichero de configuracion con la password en el contenido
$cfg = 'C:\Apps\WebApp'
New-Item -ItemType Directory -Force -Path $cfg | Out-Null
@"
<configuration>
  <connectionStrings>
    <add name="db" connectionString="Server=.;Uid=labadmin;Password=$PASS;" />
  </connectionStrings>
</configuration>
"@ | Set-Content -Path "$cfg\web.config" -Encoding UTF8

# 5. Fichero con 'password' en el NOMBRE
"labadmin : $PASS  (no borrar, recordatorio)" | Set-Content -Path 'C:\Users\Public\passwords-old.txt' -Encoding UTF8

# 6. Registro de Windows: una 'app' que guarda la password en claro
New-Item -Path 'HKLM:\SOFTWARE\LabApp' -Force | Out-Null
Set-ItemProperty -Path 'HKLM:\SOFTWARE\LabApp' -Name 'Password' -Value $PASS
Set-ItemProperty -Path 'HKLM:\SOFTWARE\LabApp' -Name 'User'     -Value 'labadmin'

Write-Host "`n[+] Credenciales de 'labadmin' plantadas en 5 ubicaciones clasicas." -ForegroundColor Green
Write-Host "[i] Inicia sesion como 'lowpriv' (Lab12345!) y ejecuta enumerate.ps1 / exploit.ps1" -ForegroundColor Yellow
