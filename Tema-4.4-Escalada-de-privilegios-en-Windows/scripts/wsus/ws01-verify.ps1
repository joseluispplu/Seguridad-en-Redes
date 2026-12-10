# ws01-verify.ps1 — Comprueba si CORP\empleado1 es miembro de Administradores en WS01.
param([string]$Group = "Administradores", [string]$User = "CORP\empleado1")
Write-Host "[*] Miembros de $Group :"
net localgroup $Group
$members = (net localgroup $Group) -join "`n"
if ($members -match [regex]::Escape($User)) { Write-Host "[+] EXITO: $User ESTA en $Group." -ForegroundColor Green }
else { Write-Host "[-] $User NO aparece (revisa idioma del grupo o el payload)." -ForegroundColor Yellow }
