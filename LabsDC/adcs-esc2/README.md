# Laboratorio — AD CS ESC2 (EKU "Any Purpose" → agente de inscripción)

PoC educativa en un lab **aislado** con **AD CS**. **ESC2** = plantilla con **EKU "Any Purpose"**
(`2.5.29.37.0`) o **sin EKU**, y enroll para usuarios sin privilegios.

## ¿En qué se diferencia de ESC1?
- **ESC1**: la plantilla deja **elegir el sujeto** (`ENROLLEE_SUPPLIES_SUBJECT`) → impersonas
  *directamente* poniendo `administrator` en el **SAN**.
- **ESC2 (puro)**: **no** eliges el sujeto (sale a tu nombre), pero el cert vale para **cualquier
  propósito**, incluido **Certificate Request Agent** → lo usas como **agente de inscripción**
  para pedir un cert **"on behalf of" el Administrator** (`-on-behalf-of`), camino tipo **ESC3**.
- Solo coinciden si la plantilla ESC2 *además* tuviera `ENROLLEE_SUPPLIES_SUBJECT` (sería ESC1).

> MITRE ATT&CK: **T1649**.

## Ficheros
- `setup-vulnerable.ps1` — crea `lowpriv`, duplica `User` en `ESC2Vuln` con **EKU Any Purpose**
  (sin enrollee-supplies-subject) y enroll para `lowpriv`; publica la plantilla.
- `exploit.sh`           — (Kali) `certipy req` (cert agente) → `certipy req -on-behalf-of administrator` → `certipy auth`.
- `cleanup.ps1`          — despublica/borra la plantilla y el usuario.

## Flujo
1. (Admin DC/CA) `setup-vulnerable.ps1`
2. (Kali) `./exploit.sh <DC_IP> <dom> lowpriv <pass> <NombreCA> ESC2Vuln User`
3. (Admin DC/CA) `cleanup.ps1` + restaura snapshot.

## Detección / defensa
- No publicar plantillas con **Any Purpose / sin EKU** y enroll amplio.
- Restringir el rol **Certificate Request Agent**; exigir aprobación del manager.
- `certipy find -vulnerable` para auditar; vigilar peticiones **on-behalf-of**.
