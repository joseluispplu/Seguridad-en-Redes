#requires -RunAsAdministrator
# === EJECUTAR EN: DC01 (como Domain Admin) ===
# Revierte la persistencia DSRM: vuelve el comportamiento al valor seguro (solo consola DSRM).
$key='HKLM:\SYSTEM\CurrentControlSet\Control\Lsa'
Set-ItemProperty -Path $key -Name DsrmAdminLogonBehavior -Value 0 -ErrorAction SilentlyContinue
Write-Host "[+] DsrmAdminLogonBehavior=0 (logon de red DSRM deshabilitado)." -ForegroundColor Green
Write-Host "[!] DEFENSA: mantener DsrmAdminLogonBehavior en 0/ausente; rotar la pass DSRM periodicamente." -ForegroundColor Red
