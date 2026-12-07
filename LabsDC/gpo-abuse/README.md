# Laboratorio — GPO Abuse (GPO editable → SYSTEM)

PoC educativa en un lab **aislado**. Si un usuario sin privilegios puede **editar una GPO**
enlazada a una OU o al dominio, puede inyectar una **Immediate Scheduled Task** que se ejecuta
como **SYSTEM** en todas las máquinas afectadas → escalada y movimiento lateral masivo (p. ej.
añadirse a *Administrators* local o crear un usuario).

> MITRE ATT&CK: **T1484.001** (Group Policy Modification).

## Requisitos
- DC del laboratorio (módulo **GroupPolicy** / RSAT) y, para probar el efecto, una máquina unida al dominio.
- Kali con **pygpoabuse** (Hackndo) o un Windows con **SharpGPOAbuse**.

## Ficheros
- `setup-vulnerable.ps1` — (Admin DC) crea `lowpriv`, crea y enlaza `VulnGPO` al dominio y da a
  `lowpriv` permiso **GpoEditDeleteModifySecurity** (editar) sobre ella.
- `exploit.sh`           — (Kali) `pygpoabuse` inyecta una tarea inmediata (SYSTEM) que añade `lowpriv` a admins locales.
- `cleanup.ps1`          — (Admin DC) desenlaza/borra la GPO, limpia el grupo y borra la cuenta.

## Flujo
1. (Admin DC) `setup-vulnerable.ps1` → anota el **GUID** (`Get-GPO VulnGPO`).
2. (Kali) `./exploit.sh <dom> lowpriv <pass> <DC_IP> <GPO_GUID>`
3. En la máquina víctima: `gpupdate /force` (o esperar el refresco) → efecto aplicado.
4. (Admin DC) `cleanup.ps1`

## Detección / defensa
- **Ningún** usuario sin privilegios debe tener *Edit* sobre GPOs enlazadas — auditar con `Get-GPPermission`.
- Vigilar cambios en **SYSVOL** (ScheduledTasks.xml, GptTmpl.inf) y el evento **5136** sobre objetos GPO.
- Modelo de delegación de GPOs por tiers; revisar rutas "GPO → ejecución" en BloodHound.
