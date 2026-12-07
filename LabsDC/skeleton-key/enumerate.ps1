# === EJECUTAR EN: DC01 ===
# Comprueba si el DC es susceptible (LSASS sin proteger) o si skeleton key seria bloqueada.
$ErrorActionPreference='SilentlyContinue'
$ppl=(Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Lsa' -Name RunAsPPL).RunAsPPL
Write-Host "[i] RunAsPPL (LSA Protection): $([string]::IsNullOrEmpty($ppl) ? 'NO (LSASS desprotegido -> skeleton key funcionaria)' : $ppl)" -ForegroundColor Yellow
try {
  $cg=(Get-CimInstance Win32_DeviceGuard -Namespace root\Microsoft\Windows\DeviceGuard).SecurityServicesRunning
  Write-Host "[i] Credential Guard: $($(if($cg -contains 1){'ACTIVO (bloquea skeleton key y robo de LSASS)'}else{'inactivo'}))" -ForegroundColor Yellow
} catch {}
# Politica de cifrado Kerberos (skeleton key por defecto solo afecta RC4)
Write-Host "[i] Recuerda: por defecto skeleton key parchea RC4_HMAC; cuentas que fuerzan AES pueden resistir." -ForegroundColor Gray
