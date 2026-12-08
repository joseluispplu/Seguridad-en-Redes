# PoC1 — Scheduled Task con script/binario escribible (Vía A)

Una tarea que corre como **SYSTEM** ejecuta un **script/exe que un usuario normal puede MODIFICAR**
(permisos débiles sobre el fichero o su carpeta). Inyectas tus comandos → corren como SYSTEM. MITRE
**T1053.005**. VM aislada, solo educativo.

## Uso
1. `setup-vulnerable.ps1` — (Admin) crea `LabMaintenance` (SYSTEM, cada minuto) → `C:\Scripts\mantenimiento.bat`,
   con la carpeta **escribible por Users**. Crea `lowpriv` / `Lab12345!`.
2. `enumerate.ps1`        — (lowpriv) detecta tareas privilegiadas con **acción escribible**.
3. `exploit.ps1`         — (lowpriv) inyecta comandos en el `.bat`; al disparo → admin (`pwned`).
4. `cleanup.ps1`         — (Admin) borra tarea, carpeta y usuarios.

## Defensa
Permisos correctos sobre scripts/carpetas de tareas; no ejecutar como SYSTEM desde rutas escribibles.
winPEAS ("Scheduled Applications") / PrivescCheck lo marcan.
