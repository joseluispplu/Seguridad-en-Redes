# enumerate.ps1  (WS01) -- estado de LLMNR y NBT-NS. Antes del ataque y en el paso H.
$v = (Get-ItemProperty 'HKLM:\Software\Policies\Microsoft\Windows NT\DNSClient' -Name EnableMulticast -ErrorAction SilentlyContinue).EnableMulticast
if ($v -eq 0) { Write-Host '[+] LLMNR desactivado por directiva (EnableMulticast = 0).' -ForegroundColor Green }
else          { Write-Host '[!] LLMNR activo: envenenable.' -ForegroundColor Red }
Write-Host '[*] NBT-NS por adaptador (NetbiosOptions: 0 = lo dice el DHCP, 1 = activo, 2 = desactivado):'
Get-ChildItem 'HKLM:\SYSTEM\CurrentControlSet\Services\NetBT\Parameters\Interfaces' | ForEach-Object {
    '    {0}  NetbiosOptions={1}' -f $_.PSChildName, (Get-ItemProperty $_.PSPath).NetbiosOptions }
Write-Host '[i] Con NetbiosOptions = 0 manda el DHCP: ipconfig /all muestra "NetBIOS sobre TCP/IP".'
