# Laboratorio — AD CS ESC1 (la plantilla deja elegir el sujeto)

PoC educativa en un lab **aislado** con **AD CS** (Enterprise CA). **ESC1** = una plantilla con
`ENROLLEE_SUPPLIES_SUBJECT` + EKU de **Client Authentication** + **enroll** para usuarios sin
privilegios y **sin aprobación**. El atacante pide un certificado indicando un **UPN arbitrario**
(`administrator`) y luego autentica con **PKINIT** → obtiene el hash NT / TGT del Administrador.

> MITRE ATT&CK: **T1649** (Steal or Forge Authentication Certificates).

## Requisitos
- DC con **AD CS** (Enterprise CA) instalado y operativo.
- Kali con **Certipy** (`pipx install certipy-ad`).
- Entorno recomendado: **GOAD** (ya trae ESC1-8) o tu DC + este setup.

## Ficheros
- `setup-vulnerable.ps1` — (Admin DC/CA) crea `lowpriv`, duplica `User` en `ESC1Vuln`, marca
  `ENROLLEE_SUPPLIES_SUBJECT`, concede Enroll a `lowpriv` y publica la plantilla.
- `exploit.sh`           — (Kali) `certipy find/req/auth`: pide el cert como `administrator` y autentica.
- `cleanup.ps1`          — (Admin DC/CA) despublica y borra la plantilla y el usuario.

## Flujo
1. (Admin DC) `setup-vulnerable.ps1`
2. (Kali) `./exploit.sh <DC_IP> <dom> lowpriv <pass> <NombreCA> ESC1Vuln`
3. (Admin DC) `cleanup.ps1` + **restaura snapshot** (toca la PKI).

## Detección / defensa
- Quitar `ENROLLEE_SUPPLIES_SUBJECT` salvo necesidad; exigir **aprobación del manager**.
- No dar **Enroll** a *Authenticated Users* en plantillas con Client Auth.
- Auditar emisión de certificados con UPN/SAN de cuentas privilegiadas; revisar con `certipy find -vulnerable`.
