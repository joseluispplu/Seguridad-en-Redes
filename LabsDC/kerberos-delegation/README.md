# Laboratorio — Delegación de Kerberos (Constrained / S4U y RBCD)

PoC de escalada/movimiento lateral abusando de **delegación Kerberos restringida** (MITRE
**T1558.003**) y **RBCD**. Requiere un **dominio AD de laboratorio aislado**. Solo educativo.

> Técnica de **dominio**, NO de un Windows aislado: Kerberos y la delegación son del directorio
> (no existen en workgroup). Ver también `LabsDC/unconstrained-delegation/`. Tools externas
> (las descarga el alumno): **Rubeus**, **Powermad**, **Impacket**, mimikatz.

## Dos variantes
- **Constrained Delegation (S4U2Self + S4U2Proxy)** — una cuenta de servicio tiene
  `msDS-AllowedToDelegateTo` hacia un SPN (p. ej. `CIFS/DC01`) y "protocol transition"
  (`TRUSTED_TO_AUTH_FOR_DELEGATION`). Si comprometes esa cuenta, puedes **suplantar a cualquier
  usuario** (incluido Administrador) contra ese servicio → acceso al recurso (p. ej. C$ del DC).
- **RBCD (Resource-Based Constrained Delegation)** — si tienes **GenericWrite/GenericAll sobre un
  equipo**, escribes su `msDS-AllowedToActOnBehalfOfOtherIdentity` apuntando a una cuenta de equipo
  que controlas → S4U para suplantar a cualquier usuario contra ESE equipo. El **"paso 0"** es el
  **ACE** que te da esa escritura (enlaza con *Abuso de ACLs/DACLs en AD*): el `setup` lo monta
  concediendo a **`lowpriv` GenericWrite sobre `WEB01$`**, así el ataque es reproducible de principio
  a fin (no parte "en el aire").

## Topología
- **DC01** (`LAB.local`) — controlador de dominio (aquí se ejecuta `setup`/`cleanup`).
- **`svc_web`** — cuenta de servicio con constrained delegation (escenario A).
- **`WEB01$`** — equipo objetivo del RBCD (escenario B). **Sintético** (objeto de equipo en el AD):
  basta para escribir el RBCD y **emitir el TGS S4U** (`klist`). Para acceder *de verdad* a
  `\\WEB01\C$` haría falta que `WEB01` fuese un **host real** unido al dominio.
- **`lowpriv`** — usuario atacante del escenario RBCD; el `setup` le concede **GenericWrite sobre
  `WEB01$`**.
- **Atacante** — host del dominio o Kali con Rubeus/Impacket. Constrained: parte de haber comprometido
  `svc_web`. RBCD: actúa como `lowpriv`.

### Objetivo del RBCD: dos modos (mismo script, según infraestructura)
El `setup` **crea `WEB01$` solo si no existe**, así que `-Target` admite:
- **Sintético (por defecto)** — solo necesitas el DC. Demuestra el **chain completo de atributos** y la
  **emisión del TGS S4U** (`klist`). No hay `\\WEB01\C$` real (no hay host detrás).
- **Miembro real** — `setup ... -Target NOMBRE_DE_UN_MIEMBRO`: el `setup` **reutiliza** ese objeto de
  equipo y le concede el GenericWrite; tras el S4U, `dir \\NOMBRE_DE_UN_MIEMBRO\C$` da **acceso real**
  (impersonando Administrador) → demostración tangible. Recomendado si tienes un miembro unido al dominio.

## Herramientas (descarga el alumno, NO se empaquetan)
- Rubeus: github.com/GhostPack/Rubeus
- Powermad (crear cuentas de equipo): github.com/Kevin-Robertson/Powermad
- Impacket (alternativa Linux): getST.py / rbcd.py / findDelegation.py

## Uso
1. `setup-vulnerable.ps1`  — **en DC01 (Domain Admin)**: monta **A)** `svc_web` con SPN + delegación
   restringida a `CIFS/DC01` y protocol transition; y **B)** `WEB01$` + concede a `lowpriv`
   **GenericWrite** sobre él (paso 0 del RBCD).
2. `enumerate.ps1`         — **en un miembro**: localiza constrained, RBCD ya escrito y **quién tiene
   escritura sobre equipos** (el ACE que habilita el RBCD) + `MachineAccountQuota`.
3. `exploit-constrained.ps1` — **atacante** (con el hash de `svc_web`): Rubeus S4U → suplanta
   Administrador contra `CIFS/DC01` → C$ del DC.
4. `exploit-rbcd.ps1`     — **atacante como `lowpriv`** (ya tiene GenericWrite sobre `WEB01$`): crea
   `evilpc$` (Powermad), escribe el RBCD y hace S4U → TGS para suplantar admin contra `WEB01`.
5. `cleanup.ps1`          — **en DC01**: revierte constrained + RBCD (ACE, atributo, `WEB01$`,
   `evilpc$`) y borra `svc_web`/`lowpriv`.

## Detección / defensa
- Marca cuentas privilegiadas como **"Sensitive, cannot be delegated"** + **Protected Users**.
- Limita quién puede crear cuentas de equipo (`ms-DS-MachineAccountQuota = 0`) → frena RBCD.
- Audita `msDS-AllowedToDelegateTo` y `msDS-AllowedToActOnBehalfOfOtherIdentity`; revisa ACEs (BloodHound).
