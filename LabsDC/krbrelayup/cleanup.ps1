#requires -RunAsAdministrator
# cleanup.ps1  (DC01, administrador del dominio) -- revertir el ejercicio KrbRelayUp.
Import-Module ActiveDirectory
# --- comun a los scripts de PowerShell: ensena cada comando antes de ejecutarlo ---
function Paso([string]$Letra, [string]$Que, [scriptblock]$Cmd) {
    Write-Host "`n[$Letra] $Que" -ForegroundColor Cyan
    Write-Host ("    PS> " + $Cmd.ToString().Trim()) -ForegroundColor Gray
    $r = Read-Host "    Intro para ejecutarlo, s para saltarlo"
    if ($r -ne 's') { & $Cmd }
}
Paso 'R1' 'Borrar los equipos creados (EVIL, EVIL2), si existen' {
    foreach ($e in 'EVIL','EVIL2') { Get-ADComputer -Filter "Name -eq '$e'" | Remove-ADComputer -Confirm:$false }
}
Paso 'R2' 'Quitar la RBCD y la Shadow Credential de WS01' {
    Set-ADComputer WS01 -Clear 'msDS-AllowedToActOnBehalfOfOtherIdentity','msDS-KeyCredentialLink'
}
Paso 'R3' 'Cuota de equipos otra vez a 10' { Set-ADDomain corp.local -Replace @{'ms-DS-MachineAccountQuota'=10} }
Write-Host "`n[R4] Firma LDAP: dejala como en AD-44 (Ninguno) en la Default Domain Controllers Policy y gpupdate /force." -ForegroundColor Yellow
Write-Host "[R5] En WS01, como administrador:  sc.exe delete KrbSCM" -ForegroundColor Yellow
