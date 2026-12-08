#requires -RunAsAdministrator
# === LAB: deja la VM como estaba ===
$ErrorActionPreference = 'SilentlyContinue'
$code = (Get-ChildItem 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall' |
         Where-Object { (Get-ItemProperty $_.PSPath).DisplayName -eq 'CorpAgent' }).PSChildName
Remove-Item 'C:\ProgramData\CorpAgent' -Recurse -Force      # antes: la desinstalacion tambien ejecuta 'Check'
if ($code) { Start-Process msiexec.exe -ArgumentList "/x $code /qn" -Wait }
Remove-Item (Join-Path $env:TEMP 'corpagent') -Recurse -Force
Remove-LocalGroupMember -SID 'S-1-5-32-544' -Member lowpriv
net user lowpriv /delete 2>$null
Write-Host "[+] Laboratorio limpiado (CorpAgent desinstalado, carpeta y usuario borrados)." -ForegroundColor Green
