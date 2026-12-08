#requires -RunAsAdministrator
# === LAB: Ejecutable de servicio inseguro (Service Binary Permissions Weakness) ===
# Ejecutar COMO ADMINISTRADOR en una VM de laboratorio aislada.
# Aqui la vuln NO es la config ni la clave de registro: es la ACL del PROPIO
# binario .exe del servicio, que un usuario normal puede SOBRESCRIBIR.
$ErrorActionPreference = 'Stop'

$svcName = 'WeakBinSvc'
$dir     = 'C:\Program Files\WeakBin Service'
$exe     = Join-Path $dir 'service.exe'

# 1. Carpeta + binario "legitimo" del servicio (placeholder que solo espera)
New-Item -ItemType Directory -Path $dir -Force | Out-Null
$csSrc = 'class S { static void Main(){ System.Threading.Thread.Sleep(3000); } }'
$csFile = Join-Path $env:TEMP 'svc.cs'
Set-Content -Path $csFile -Value $csSrc -Encoding ASCII
$csc = "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
if (-not (Test-Path $csc)) { $csc = "$env:WINDIR\Microsoft.NET\Framework\v4.0.30319\csc.exe" }
& $csc /nologo /target:exe /out:"$exe" "$csFile" | Out-Null

# 2. PERMISOS DEBILES sobre el .exe: 'Usuarios' puede MODIFICAR/sobrescribir el binario
#    (la ruta va BIEN entrecomillada: no es Unquoted; el fallo es la ACL del fichero)
icacls "$exe" /grant "*S-1-5-32-545:(M)" | Out-Null   # *S-1-5-32-545 = BUILTIN\Users

# 3. Servicio que ejecuta ese binario como LocalSystem (auto)
# (New-Service: en PowerShell \" NO escapa la comilla y sc.exe recibiria una ruta rota)
New-Service -Name $svcName -BinaryPathName "`"$exe`"" -StartupType Automatic -DisplayName "Weak Binary Service" | Out-Null

# 4. (OPCIONAL) permitir que un usuario normal arranque/pare el servicio
$sd = (sc.exe sdshow $svcName | Where-Object { $_ -match '^D:' })
if ($sd) {
    $newSd = $sd -replace '^(D:[^S]*)', '$1(A;;RPWP;;;AU)'
    sc.exe sdset $svcName "$newSd" | Out-Null
}

# 5. (OPCIONAL) usuario sin privilegios
net user lowpriv 'Lab12345!' /add 2>$null

Write-Host "`n[+] Servicio '$svcName' (LocalSystem) ejecuta:  $exe" -ForegroundColor Green
Write-Host "[+] Permisos del binario (busca Users/Usuarios con (M)/(W)):" -ForegroundColor Green
icacls "$exe"
Write-Host "[i] Inicia sesion como 'lowpriv' (Lab12345!) y ejecuta exploit.ps1" -ForegroundColor Yellow
