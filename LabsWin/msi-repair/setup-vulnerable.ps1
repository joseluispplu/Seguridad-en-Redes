#requires -RunAsAdministrator
# === LAB: MSI con custom action diferida SIN suplantacion (se repara como SYSTEM) ===
# Ejecutar COMO ADMINISTRADOR en una VM de laboratorio AISLADA. Solo educativo.
param([string]$WixDir = 'C:\wix')     # wix314-binaries.zip descomprimido
$ErrorActionPreference = 'Stop'

$candle = Join-Path $WixDir 'candle.exe'; $light = Join-Path $WixDir 'light.exe'
if (-not (Test-Path $candle)) {
    Write-Host "[!] No encuentro $candle. Descarga wix314-binaries.zip (github.com/wixtoolset/wix3/releases)" -ForegroundColor Red
    Write-Host "    y descomprimelo en $WixDir (necesita .NET Framework 3.5)." -ForegroundColor Red
    return
}

# 1. El paquete: una clave de registro y la accion 'Check' (diferida, Impersonate=no)
$build = Join-Path $env:TEMP 'corpagent'
New-Item -ItemType Directory -Force -Path $build | Out-Null
@'
<Wix xmlns="http://schemas.microsoft.com/wix/2006/wi">
 <Product Id="*" Name="CorpAgent" Version="1.0.0" Manufacturer="Corp" Language="3082"
  UpgradeCode="6f1d6c7e-1c6b-4c1e-9a0e-2b7d4c1a9e11">
  <Package InstallerVersion="500" InstallScope="perMachine" Compressed="yes"/>
  <MediaTemplate EmbedCab="yes"/>
  <Directory Id="TARGETDIR" Name="SourceDir">
   <Component Id="Reg" Guid="*">
    <RegistryValue Root="HKLM" Key="Software\CorpAgent" Name="v" Value="1" Type="string" KeyPath="yes"/>
   </Component>
  </Directory>
  <Feature Id="Main"><ComponentRef Id="Reg"/></Feature>
  <CustomAction Id="Check" Directory="TARGETDIR" Execute="deferred" Impersonate="no" Return="ignore"
   ExeCommand='[SystemFolder]cmd.exe /c "[CommonAppDataFolder]CorpAgent\check.bat"'/>
  <InstallExecuteSequence><Custom Action="Check" Before="InstallFinalize"/></InstallExecuteSequence>
 </Product>
</Wix>
'@ | Set-Content -Path "$build\agent.wxs" -Encoding UTF8

Push-Location $build
& $candle -nologo agent.wxs | Out-Null
& $light  -nologo agent.wixobj -o CorpAgent.msi | Out-Null
Pop-Location

# 2. Instalarlo para todo el equipo
Start-Process msiexec.exe -ArgumentList "/i `"$build\CorpAgent.msi`" /qn" -Wait
$code = (Get-ChildItem 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall' |
         Where-Object { (Get-ItemProperty $_.PSPath).DisplayName -eq 'CorpAgent' }).PSChildName

# 3. Usuario sin privilegios
net user lowpriv 'Lab12345!' /add 2>$null | Out-Null

Write-Host "`n[+] CorpAgent instalado. ProductCode: $code" -ForegroundColor Green
Write-Host "[+] C:\ProgramData\CorpAgent existe? $(Test-Path C:\ProgramData\CorpAgent)  (debe ser False)" -ForegroundColor Green
Write-Host "[i] Inicia sesion como 'lowpriv' (Lab12345!) y ejecuta enumerate.ps1 / exploit.ps1." -ForegroundColor Yellow
