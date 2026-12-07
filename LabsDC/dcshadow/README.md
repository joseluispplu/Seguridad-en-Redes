# Laboratorio — DCShadow (registrar un DC falso para inyectar cambios)

PoC educativa en un lab **aislado**. DCShadow registra **temporalmente** un "controlador de
dominio" falso y **empuja cambios** al directorio mediante **replicación (DRSUAPI)**, saltándose
el registro de cambios habitual → persistencia **sigilosa**. Demo clásica: inyectar el SID de
**Domain Admins** (RID 512) en el **SIDHistory** de un usuario sin privilegios, que pasa a tener
derechos de DA **sin aparecer** como miembro del grupo.

> MITRE ATT&CK: **T1207** (Rogue Domain Controller).

## Requisitos
- DC del laboratorio + un equipo del dominio con **mimikatz.exe** y **PsExec64.exe**.
- Privilegios de **Domain Admin** (o los derechos de replicación delegados). NO toca LSASS.

## Ficheros
- `setup-vulnerable.ps1` — (Admin DC) crea `lowpriv` e imprime el SID de Domain Admins a inyectar.
- `enumerate.ps1`        — muestra el SIDHistory del objetivo y busca DCs (nTDSDSA) extra.
- `exploit.ps1`          — **guía interactiva**: imprime los comandos exactos para las DOS sesiones de mimikatz.
- `cleanup.ps1`          — (Admin DC) borra el usuario (elimina el SIDHistory) y avisa de residuos.

## Flujo
1. (Admin DC) `setup-vulnerable.ps1` → anota el SID de Domain Admins.
2. (equipo del dominio) `exploit.ps1` y sigue los pasos:
   - mimikatz **#1 (SYSTEM)**: `lsadump::dcshadow /object:lowpriv /attribute:SIDHistory /value:<SID-512>`
   - mimikatz **#2 (Domain Admin)**: `lsadump::dcshadow /push`
3. (cualquiera) `enumerate.ps1` → `lowpriv` tiene el SID de DA en SIDHistory.
4. (Admin DC) `cleanup.ps1`.

## Detección / defensa
- Alertar de **altas de objetos nTDSDSA** y de **replicación (DRSUAPI)** desde equipos que **no** son DCs.
- Vigilar cambios en SIDHistory / primaryGroupID y eventos de replicación fuera de la ventana habitual.
- Mínimo privilegio: solo los DC deberían poder replicar; revisar derechos `DS-Replication-*`.
