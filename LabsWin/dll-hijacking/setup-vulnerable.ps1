#requires -RunAsAdministrator
# === LAB: aplicacion (servicio SYSTEM) vulnerable a DLL Hijacking ===
# Ejecutar COMO ADMINISTRADOR en una VM de laboratorio aislada.
$ErrorActionPreference = 'Stop'

$svcName = 'DllHijackSvc'
$dir     = 'C:\DllSvc'
$exe     = Join-Path $dir 'VulnApp.exe'

# 1. Carpeta de la aplicacion (sera ESCRIBIBLE por usuarios -> ahi cae la DLL)
New-Item -ItemType Directory -Path $dir -Force | Out-Null

# 2. Compilar la app "vulnerable": carga hijackme.dll POR NOMBRE.
#    LoadLibrary("hijackme.dll") busca primero en el directorio del .exe.
$csSrc = @'
using System;
using System.Runtime.InteropServices;
class VulnApp {
  [DllImport("kernel32.dll", SetLastError=true)]
  static extern IntPtr LoadLibrary(string name);
  static void Main() {
    // Falta hijackme.dll en la carpeta -> hueco para el secuestro
    LoadLibrary("hijackme.dll");
    System.Threading.Thread.Sleep(2000);
  }
}
'@
$csFile = Join-Path $env:TEMP 'VulnApp.cs'
Set-Content -Path $csFile -Value $csSrc -Encoding ASCII
$csc = "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
if (-not (Test-Path $csc)) { $csc = "$env:WINDIR\Microsoft.NET\Framework\v4.0.30319\csc.exe" }
& $csc /nologo /target:exe /out:"$exe" "$csFile" | Out-Null

# 3. La carpeta de la app, ESCRIBIBLE por 'Usuarios' (asi el atacante deja la DLL)
icacls "$dir" /grant "*S-1-5-32-545:(OI)(CI)(M)" | Out-Null   # *S-1-5-32-545 = BUILTIN\Users

# 4. Servicio que ejecuta la app como LocalSystem (auto)
# (New-Service: en PowerShell \" NO escapa la comilla y sc.exe recibiria una ruta rota)
New-Service -Name $svcName -BinaryPathName "`"$exe`"" -StartupType Automatic -DisplayName "DLL Hijack Lab Service" | Out-Null

# 5. (OPCIONAL) permitir que un usuario normal arranque/pare el servicio
$sd = (sc.exe sdshow $svcName | Where-Object { $_ -match '^D:' })
if ($sd) {
    $newSd = $sd -replace '^(D:[^S]*)', '$1(A;;RPWP;;;AU)'
    sc.exe sdset $svcName "$newSd" | Out-Null
}

# 6. (OPCIONAL) usuario sin privilegios
net user lowpriv 'Lab12345!' /add 2>$null

Write-Host "`n[+] Servicio '$svcName' creado. Carga 'hijackme.dll' desde $dir (escribible)." -ForegroundColor Green
icacls "$dir"
Write-Host "[i] Falta la DLL: el hueco esta listo. Inicia sesion como 'lowpriv' y usa exploit.ps1" -ForegroundColor Yellow
