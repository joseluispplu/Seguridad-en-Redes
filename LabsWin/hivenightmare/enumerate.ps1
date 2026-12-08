# === LAB: comprobar HiveNightmare (como usuario SIN privilegios) ===
# Vulnerable si BUILTIN\Users puede LEER la SAM y existe una shadow copy que la contiene.
# No enumeramos VSS (requiere admin): probamos a ABRIR la SAM en cada shadow copy por indice.
$cfg = "$env:SystemRoot\System32\config"

Write-Host "[*] ACL de la SAM viva (basta con poder leer la DACL):" -ForegroundColor Cyan
icacls "$cfg\SAM"
if (icacls "$cfg\SAM" 2>$null | Select-String -Pattern 'BUILTIN\\(Users|Usuarios).*\((R|RX)\)') {
    Write-Host "[+] VULNERABLE: BUILTIN\Users tiene lectura sobre la SAM." -ForegroundColor Green
} else {
    Write-Host "[-] No parece vulnerable (Users sin lectura sobre la SAM)." -ForegroundColor Red
}

Write-Host "`n[*] Buscando una shadow copy con la SAM LEGIBLE (indices 1..20):" -ForegroundColor Cyan
$found = $false
for ($i = 1; $i -le 20; $i++) {
    $p = "\\?\GLOBALROOT\Device\HarddiskVolumeShadowCopy$i\Windows\System32\config\SAM"
    try {
        $fs = [System.IO.File]::OpenRead($p); $fs.Close()
        Write-Host "[+] Legible -> HarddiskVolumeShadowCopy$i" -ForegroundColor Green
        $found = $true
    } catch {}
}
if (-not $found) { Write-Host "[!] Ninguna shadow copy con SAM legible (¿setup ejecutado?)." -ForegroundColor Yellow }

Write-Host "`n[i] La SAM viva esta bloqueada; se lee desde \\?\GLOBALROOT\...HarddiskVolumeShadowCopyN\Windows\System32\config\SAM" -ForegroundColor Yellow
Write-Host "[i] PoC publica equivalente: Invoke-HiveNightmare.ps1 / HiveNightmare.exe (GossiTheDog). Sigue con exploit.ps1." -ForegroundColor Yellow
