# === LAB: comprobar Boot/Logon Autostart Execution (como 'lowpriv') ===
# Lista las entradas de autoarranque y marca [ESCRIBIBLE] aquellas cuyo destino puedo reescribir.
$ErrorActionPreference = 'SilentlyContinue'

function Test-Writable($path) {
    $p = $path.Trim('"'); if ($p -match '^(.*?\.(exe|bat|cmd|ps1|vbs|dll))') { $p = $matches[1] }
    if (-not (Test-Path $p)) { return $false }
    try { $fs = [System.IO.File]::Open($p,'Open','Write'); $fs.Close(); return $true } catch { return $false }
}

$keys = @(
    'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run',
    'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\RunOnce',
    'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run'
)
foreach ($k in $keys) {
    Write-Host "[*] $k" -ForegroundColor Cyan
    $props = Get-Item $k | Select-Object -ExpandProperty Property
    foreach ($name in $props) {
        $val = (Get-ItemProperty $k).$name
        $w = Test-Writable $val
        $tag = if ($w) { '[ESCRIBIBLE -> explotable]' } else { '' }
        $col = if ($w) { 'Green' } else { 'Gray' }
        Write-Host ("    {0,-16} = {1}  {2}" -f $name, $val, $tag) -ForegroundColor $col
    }
}
Write-Host "`n[*] Carpetas de Inicio (Startup) — otra via de autoarranque:" -ForegroundColor Cyan
Write-Host "    $env:ProgramData\Microsoft\Windows\Start Menu\Programs\StartUp" -ForegroundColor Gray
Write-Host "[i] Si ves [ESCRIBIBLE] -> exploit.ps1 (reescribe ese destino con tu payload)." -ForegroundColor Yellow
