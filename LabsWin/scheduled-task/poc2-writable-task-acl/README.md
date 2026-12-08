# PoC2 — Scheduled Task con DACL del objeto modificable (Vía B)

Aquí el script de la tarea es fijo y **no escribible**; el fallo es la **DACL del objeto tarea**, que
permite a un usuario normal **cambiar su acción** (`schtasks /change`). Reescribes la acción → corre
como **SYSTEM**. MITRE **T1053.005**. VM aislada, solo educativo.

## Uso
1. `setup-vulnerable.ps1` — (Admin) crea `LabMaintenance2` (SYSTEM) y le pone una **DACL débil** (write
   para *Authenticated Users*) vía COM `RegisterTaskDefinition` + **SDDL** (`...;AU`). Crea `lowpriv`.
2. `enumerate.ps1`        — (lowpriv) detecta tareas privilegiadas cuya **definición es modificable**.
3. `exploit.ps1`         — (lowpriv) `schtasks /change /tn LabMaintenance2 /tr <payload>` → admin (`pwned`).
4. `cleanup.ps1`         — (Admin) borra la tarea y los usuarios.

## Diferencia con PoC1
- **PoC1 (Vía A):** escribible el **fichero** que la tarea ejecuta.
- **PoC2 (Vía B):** escribible la **propia tarea** (su DACL) → cambias la acción.

## Defensa
Restringir la **DACL de las tareas** a administradores/SYSTEM; revisar quién puede modificar/ejecutar
tareas privilegiadas. PrivescCheck marca tareas con DACL débil.
