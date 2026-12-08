#requires -RunAsAdministrator
<#
  setup-vulnerable.ps1  (Admin)
  Prepara el objetivo de la cadena LocalPotato + DLL Hijacking:
   - Crea C:\PrivSvc con ACL que SOLO permite escribir a Administradores/SYSTEM
     (un usuario normal NO puede dejar ahi su DLL -> por eso hace falta LocalPotato).
   - Compila un VulnApp.exe que hace LoadLibrary("hijackme.dll") desde su propia carpeta.
   - Lo instala como servicio que corre como LocalSystem.
  Solo para VM de laboratorio AISLADA y sin parchear.
#>
$ErrorActionPreference = 'Stop'
$dir = 'C:\PrivSvc'

New-Item -ItemType Directory -Force -Path $dir | Out-Null

# VulnApp: carga hijackme.dll por NOMBRE (se busca primero en su propia carpeta).
# Se compila con el csc de .NET Framework, que viene con Windows (mingw casi nunca esta).
$src = @'
using System.Runtime.InteropServices;
class V {
  [DllImport("kernel32.dll")] static extern System.IntPtr LoadLibrary(string n);
  static void Main(){ LoadLibrary("hijackme.dll"); System.Threading.Thread.Sleep(3000); }
}
'@
$srcPath = Join-Path $env:TEMP 'VulnApp.cs'
$exePath = Join-Path $dir 'VulnApp.exe'
Set-Content -Path $srcPath -Value $src -Encoding Ascii
$csc = "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
if (-not (Test-Path $csc)) { $csc = "$env:WINDIR\Microsoft.NET\Framework\v4.0.30319\csc.exe" }
& $csc /nologo /target:exe /platform:x64 /out:"$exePath" "$srcPath" | Out-Null
Remove-Item $srcPath -Force -ErrorAction SilentlyContinue

# ACL: quitar herencia y dejar escribir SOLO a Administradores y SYSTEM.
icacls $dir /inheritance:r | Out-Null
# SIDs: los nombres Administrators/Users no existen en un Windows en espanol
icacls $dir /grant:r "*S-1-5-32-544:(OI)(CI)F" "*S-1-5-18:(OI)(CI)F" "*S-1-5-32-545:(OI)(CI)RX" | Out-Null

# Servicio como LocalSystem.
sc.exe create PrivSvc binPath= "`"$exePath`"" start= demand obj= LocalSystem | Out-Null

Write-Host "[+] Listo. Servicio 'PrivSvc' (SYSTEM) carga hijackme.dll desde $dir"
Write-Host "[+] La carpeta NO es escribible por 'Users' (comprueba con: icacls $dir)"
Write-Host "[i] Falta el parche de CVE-2023-21746 en esta VM para que LocalPotato funcione."
