#requires -RunAsAdministrator
# setup-vulnerable.ps1  (DC01, administrador del dominio) -- paso A del ejercicio GPP cpassword.
param([string]$Usuario = 'pepelu', [string]$Pass = '1234')
Import-Module GroupPolicy
# --- comun a los scripts de PowerShell: ensena cada comando antes de ejecutarlo ---
function Paso([string]$Letra, [string]$Que, [scriptblock]$Cmd) {
    Write-Host "`n[$Letra] $Que" -ForegroundColor Cyan
    Write-Host ("    PS> " + $Cmd.ToString().Trim()) -ForegroundColor Gray
    $r = Read-Host "    Intro para ejecutarlo, s para saltarlo"
    if ($r -ne 's') { & $Cmd }
}
Paso 'A1' 'Crear la GPO AD44-Soporte (sin vincular) y su carpeta de preferencias en SYSVOL' {
    $script:g = New-GPO -Name 'AD44-Soporte'
    $script:d = "C:\Windows\SYSVOL\domain\Policies\{$($g.Id)}\Machine\Preferences\Groups"
    New-Item $d -ItemType Directory -Force | Out-Null
    $d
}
Paso 'A2' 'Cifrar la contrasena como Windows 2008: AES-256, IV a cero, clave publicada por Microsoft' {
    $k = [byte[]](-split ('4e9906e8fcb66cc9faf49310620ffee8f496e806cc057990209b09a433b66c1b' -replace '..','0x$& '))
    $a = [Security.Cryptography.Aes]::Create(); $a.Key = $k; $a.IV = New-Object byte[] 16
    $p = [Text.Encoding]::Unicode.GetBytes($Pass)
    $script:c = [Convert]::ToBase64String($a.CreateEncryptor().TransformFinalBlock($p,0,$p.Length)).TrimEnd('=')
    "cpassword = $c"
}
Paso 'A3' 'Escribir Groups.xml' {
@"
<?xml version="1.0" encoding="utf-8"?>
<Groups clsid="{3125E937-EB16-4b4c-9934-544FC6D24D26}">
<User clsid="{DF5F1855-51E5-4d24-8B1A-D9BDE98BA1D1}" name="$Usuario" image="2" changed="2013-05-14 10:20:00">
<Properties action="U" userName="$Usuario" description="Soporte" cpassword="$c" acctDisabled="0"/>
</User></Groups>
"@ | Set-Content "$d\Groups.xml" -Encoding UTF8
    Get-Content "$d\Groups.xml"
}
