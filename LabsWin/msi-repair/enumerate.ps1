# === LAB: buscar paquetes MSI con acciones que corren como SYSTEM al reparar (como 'lowpriv') ===
# Lee la tabla CustomAction de cada .msi de C:\Windows\Installer (legibles por cualquiera).
$ErrorActionPreference = 'SilentlyContinue'
$inst = New-Object -ComObject WindowsInstaller.Installer
function IM($o,$m,$a){ $o.GetType().InvokeMember($m,'InvokeMethod',$null,$o,$a) }
function GP($o,$p,$a){ $o.GetType().InvokeMember($p,'GetProperty',$null,$o,$a) }

Write-Host "[*] Acciones diferidas (0x400) y sin suplantacion (0x800) en C:\Windows\Installer:" -ForegroundColor Cyan
foreach ($f in Get-ChildItem 'C:\Windows\Installer\*.msi') {
    try {
        $db = IM $inst 'OpenDatabase' @($f.FullName, 0)
        $name = ''
        $pv = IM $db 'OpenView' @("SELECT ``Value`` FROM ``Property`` WHERE ``Property``='ProductName'")
        IM $pv 'Execute' $null | Out-Null; $r = IM $pv 'Fetch' $null; if ($r) { $name = GP $r 'StringData' @(1) }
        $v = IM $db 'OpenView' @('SELECT `Action`,`Type`,`Target` FROM `CustomAction`')
        IM $v 'Execute' $null | Out-Null
        while ($r = IM $v 'Fetch' $null) {
            $type = [int](GP $r 'IntegerData' @(2))
            if (($type -band 0x400) -and ($type -band 0x800)) {
                Write-Host ("[SYSTEM] {0}  ({1})  {2}  tipo {3}: {4}" -f $f.Name, $name, (GP $r 'StringData' @(1)), $type, (GP $r 'StringData' @(3))) -ForegroundColor Red
            }
        }
    } catch {}
}

Write-Host "`n[*] ProductCode de los paquetes instalados (para msiexec /fa):" -ForegroundColor Cyan
Get-ChildItem 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall' | ForEach-Object {
    $p = Get-ItemProperty $_.PSPath
    if ($p.DisplayName -eq 'CorpAgent') { Write-Host "    $($p.DisplayName)  $($_.PSChildName)" }
}
Write-Host "`n[*] Existe la carpeta del script?  $(Test-Path C:\ProgramData\CorpAgent)" -ForegroundColor Cyan
Write-Host "[i] Si la accion ejecuta un fichero que no existe en una ruta que puedes crear -> exploit.ps1" -ForegroundColor Yellow
