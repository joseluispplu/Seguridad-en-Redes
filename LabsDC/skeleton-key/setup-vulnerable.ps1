#requires -RunAsAdministrator
# === EJECUTAR EN: DC01 (como Domain Admin) ===
# ##############################################################################
# #  AVISO: Skeleton Key PARCHEA LSASS DEL DC EN MEMORIA. Solo en VM AISLADA.  #
# #  Lo bloquean/detectan LSA Protection (RunAsPPL) y Credential Guard, y lo   #
# #  marca el EDR/AV. Se elimina REINICIANDO el DC. NO usar en produccion.     #
# ##############################################################################
# Skeleton Key NO es una mala config explotable desde abajo: es PERSISTENCIA que ejecuta un
# atacante que YA es Domain Admin. Inyecta una "contrasena maestra" (por defecto: mimikatz)
# valida para CUALQUIER cuenta del dominio, conviviendo con la real -> sigiloso.
# Este "setup" solo prepara el lab: comprueba las PRECONDICIONES (que LSASS NO este protegido,
# si no, skeleton key fallara) y crea una cuenta de prueba para validar el login maestro.
$ErrorActionPreference = 'Continue'
Import-Module ActiveDirectory -ErrorAction SilentlyContinue

Write-Host "== Precondiciones (skeleton key NO funciona si LSASS esta protegido) ==" -ForegroundColor Cyan
$ppl = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Lsa' -Name RunAsPPL -ErrorAction SilentlyContinue).RunAsPPL
Write-Host ("[i] RunAsPPL (LSA Protection): {0}" -f ($(if($null -eq $ppl){'no definido (LSASS NO protegido -> vulnerable)'}else{$ppl}))) -ForegroundColor Yellow
try {
  $cg = (Get-CimInstance -ClassName Win32_DeviceGuard -Namespace root\Microsoft\Windows\DeviceGuard -ErrorAction Stop).SecurityServicesRunning
  Write-Host ("[i] Credential Guard activo: {0}" -f ($(if($cg -contains 1){'SI (bloquea skeleton key)'}else{'NO'}))) -ForegroundColor Yellow
} catch { Write-Host "[i] Credential Guard: no consultable en este host." -ForegroundColor Yellow }

# Cuenta de prueba para validar el acceso con la contrasena maestra
$Victim='victima'
if (-not (Get-ADUser -Filter "sAMAccountName -eq '$Victim'" -ErrorAction SilentlyContinue)) {
    New-ADUser -Name $Victim -SamAccountName $Victim -Enabled $true `
        -AccountPassword (ConvertTo-SecureString 'RealPass_123!' -AsPlainText -Force) -PasswordNeverExpires $true
    Write-Host "[+] Cuenta de prueba '$Victim' creada (su pass real: RealPass_123!)." -ForegroundColor Green
}
Write-Host "[i] Tras inyectar (exploit.ps1) podras entrar como '$Victim' con la pass maestra 'mimikatz'" -ForegroundColor Yellow
Write-Host "    SIN dejar de funcionar su pass real -> esa es la gracia (sigilo)." -ForegroundColor Yellow
