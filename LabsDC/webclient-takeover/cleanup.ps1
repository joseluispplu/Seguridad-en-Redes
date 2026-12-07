#requires -RunAsAdministrator
# cleanup.ps1  (DC01, administrador) -- revertir el ejercicio WebClient.
param([string]$Victima = 'WS01',
      [Parameter(Mandatory=$true)][string]$Equipo)    # el que creo ntlmrelayx, sin $
Import-Module ActiveDirectory
# --- comun a los scripts de PowerShell: ensena cada comando antes de ejecutarlo ---
function Paso([string]$Letra, [string]$Que, [scriptblock]$Cmd) {
    Write-Host "`n[$Letra] $Que" -ForegroundColor Cyan
    Write-Host ("    PS> " + $Cmd.ToString().Trim()) -ForegroundColor Gray
    $r = Read-Host "    Intro para ejecutarlo, s para saltarlo"
    if ($r -ne 's') { & $Cmd }
}
Paso 'R1' "Quitar la delegacion (RBCD) de $Victima" {
    Set-ADComputer $Victima -Clear 'msDS-AllowedToActOnBehalfOfOtherIdentity'
}
Paso 'R2' "Borrar el equipo $Equipo" { Remove-ADComputer $Equipo -Confirm:$false }
Paso 'R3' 'Borrar el registro DNS kali' {
    Remove-DnsServerResourceRecord -ZoneName corp.local -Name kali -RRType A -Force
}
