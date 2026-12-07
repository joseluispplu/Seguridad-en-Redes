#requires -RunAsAdministrator
# cleanup.ps1  (Admin, DC) — elimina la gMSA y el grupo del lab.
# NOTA: la KDS Root Key NO se elimina (es de dominio y otras gMSA podrian depender de ella).
Import-Module ActiveDirectory -ErrorAction SilentlyContinue
Remove-ADServiceAccount -Identity 'svc_gmsa' -Confirm:$false -ErrorAction SilentlyContinue
Remove-ADGroup -Identity 'gMSA_Readers' -Confirm:$false -ErrorAction SilentlyContinue
Write-Host "[+] gMSA 'svc_gmsa' y grupo 'gMSA_Readers' eliminados."
Write-Host "[i] El usuario 'lowpriv' y la KDS Root Key se dejan (compartidos con otros labs)."
