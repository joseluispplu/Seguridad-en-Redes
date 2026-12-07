# Laboratorio — AD CS ESC7 (abuso de permisos sobre la CA)

PoC educativa en un lab **aislado** con **AD CS**. **ESC7** = un usuario tiene roles de gestión
sobre la **propia CA** (`ManageCA` / `ManageCertificates`). Con ello puede: **(A)** habilitar
`EDITF_ATTRIBUTESUBJECTALTNAME2` (cualquier plantilla pasa a aceptar un **SAN arbitrario** →
pides un cert como Administrator), o **(B)** actuar de **officer** y **aprobar su propia**
petición sobre la plantilla `SubCA`. Luego PKINIT → hash NT del admin.

> MITRE ATT&CK: **T1649**.

## Ficheros
- `setup-vulnerable.ps1` — crea `lowpriv` e indica cómo darle **ManageCA** sobre la CA (certsrv / certipy / PSPKI).
- `exploit.sh`           — (Kali) Vía A (`-enable-attributesan`) y Vía B (officer + `-issue-request`).
- `cleanup.ps1`          — quita el flag SAN, reinicia certsvc y borra el usuario.

## Flujo
1. (Admin DC/CA) `setup-vulnerable.ps1` + conceder ManageCA a `lowpriv`.
2. (Kali) `./exploit.sh <DC_IP> <dom> lowpriv <pass> <NombreCA>`.
3. `certipy auth -pfx administrator.pfx` → hash NT / TGT.
4. (Admin DC/CA) `cleanup.ps1`.

## Detección / defensa
- **Mínimo privilegio** en la CA; revisar los roles ManageCA/ManageCertificates.
- **Nunca** `EDITF_ATTRIBUTESUBJECTALTNAME2`; auditar cambios de configuración de la CA y emisiones con SAN privilegiado.
