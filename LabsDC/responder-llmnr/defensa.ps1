#requires -RunAsAdministrator
# defensa.ps1  (DC01, administrador) -- pasos F y G: desactivar LLMNR (GPO) y NetBIOS (DHCP).
param([Parameter(Mandatory=$true)][string]$OU,       # DN de la OU de las estaciones
      [string]$Ambito = '10.0.2.0')                  # ambito del DHCP
# --- comun a los scripts de PowerShell: ensena cada comando antes de ejecutarlo ---
function Paso([string]$Letra, [string]$Que, [scriptblock]$Cmd) {
    Write-Host "`n[$Letra] $Que" -ForegroundColor Cyan
    Write-Host ("    PS> " + $Cmd.ToString().Trim()) -ForegroundColor Gray
    $r = Read-Host "    Intro para ejecutarlo, s para saltarlo"
    if ($r -ne 's') { & $Cmd }
}
Paso 'F' 'GPO "Desactivar LLMNR": Configuracion del equipo > Plantillas administrativas > Red > Cliente DNS > Desactivar resolucion de nombres de multidifusion' {
    New-GPO -Name 'Desactivar LLMNR' | Out-Null
    Set-GPRegistryValue -Name 'Desactivar LLMNR' -Key 'HKLM\Software\Policies\Microsoft\Windows NT\DNSClient' `
        -ValueName EnableMulticast -Type DWord -Value 0 | Out-Null
    New-GPLink -Name 'Desactivar LLMNR' -Target $OU
}
Paso 'G' 'Opcion 001 de Microsoft en el ambito del DHCP: valor 0x2 = deshabilitar NetBIOS sobre TCP/IP' {
    Set-DhcpServerv4OptionValue -ScopeId $Ambito -VendorClass 'Microsoft Windows 2000 Options' -OptionId 1 -Value 2
}
Write-Host "`n[H] En WS01: gpupdate /force ; ipconfig /release ; ipconfig /renew ; y enumerate.ps1"
