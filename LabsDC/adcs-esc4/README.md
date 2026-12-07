# Laboratorio — AD CS ESC4 (ACL abusable sobre una plantilla)

PoC educativa en un lab **aislado** con **AD CS instalado** (rol Servicios de Certificados).
ESC4 = tienes permisos peligrosos sobre el OBJETO de una plantilla de certificado, la
reconfiguras para hacerla vulnerable a **ESC1** y pides un certificado como Domain Admin.

## Requisitos
- Un DC con **AD CS** (Enterprise CA) y una plantilla publicada (p. ej. `User` o una duplicada).
- Un usuario sin privilegios al que daremos `GenericAll`/`WriteDacl` sobre la plantilla.
- Kali con **Certipy** (`pipx install certipy-ad`).
- Entorno recomendado: **GOAD** (trae AD CS con ESC1-8) o tu DC + `vulnerable-AD-plus`.

## Ficheros
- `setup-vulnerable.ps1` — (Admin DC) concede a `lowpriv` control total sobre la plantilla
  (crea la condición ESC4). Por defecto usa la plantilla `User`; cambia `$Template` si quieres una propia.
- `exploit.sh`           — (Kali, Certipy) detecta ESC4, reconfigura la plantilla a ESC1,
  pide un cert como `administrator`, y autentica (PKINIT) para obtener el hash NT / TGT.
- `cleanup.ps1`          — (Admin DC) restaura la plantilla y quita los permisos.

## Flujo
1. (Admin DC) `setup-vulnerable.ps1`
2. (Kali) `bash exploit.sh <DC_IP> <dominio> lowpriv <pass> <NombreCA> <Plantilla>`
3. (Admin DC) `cleanup.ps1`
4. **Restaura el snapshot** (el lab deja una plantilla tocada).

## Detección / defensa
- Auditar **ACLs de plantillas** (quién tiene Write/GenericAll sobre objetos `pKICertificateTemplate`).
- Privilegio mínimo en la PKI; deshabilitar `ENROLLEE_SUPPLIES_SUBJECT` salvo necesidad.
- Monitorizar emisión de certificados con SAN/UPN de cuentas privilegiadas.
- MITRE T1649 (Steal or Forge Authentication Certificates).

## Fuente
SpecterOps — «Certified Pre-Owned» (Will Schroeder & Lee Christensen).
TFM «Evaluación de Active Directory» — Marcos Seisdedos Joa (2023).
