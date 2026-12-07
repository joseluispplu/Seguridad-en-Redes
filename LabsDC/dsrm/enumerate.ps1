# === EJECUTAR EN: DC01 ===
# Comprueba el valor de DsrmAdminLogonBehavior (0/ausente=solo DSRM consola, 2=red permitida).
$key='HKLM:\SYSTEM\CurrentControlSet\Control\Lsa'
$v=(Get-ItemProperty -Path $key -Name DsrmAdminLogonBehavior -ErrorAction SilentlyContinue).DsrmAdminLogonBehavior
Write-Host "[i] DsrmAdminLogonBehavior = $([string]::IsNullOrEmpty($v) ? '(no definido)' : $v)" -ForegroundColor Yellow
if ($v -eq 2) { Write-Host "[!] =2 -> la cuenta DSRM puede autenticarse por RED (backdoor activo)." -ForegroundColor Red }
