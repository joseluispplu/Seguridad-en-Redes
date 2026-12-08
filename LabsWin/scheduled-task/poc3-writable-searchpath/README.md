# PoC3 — Scheduled Task con ruta de búsqueda / "Start in" escribible (Vía C)

El script de la tarea **no se referencia con ruta completa**: se invoca por **nombre** (`cmd /c
agentcheck.bat`) y se resuelve por la **ruta de búsqueda**. Si el **directorio de trabajo ("Start in")**
—o un directorio del **PATH del sistema**— es **escribible** por un usuario normal, este **planta** ahí
el binario y la tarea (SYSTEM) lo ejecuta. Es el primo, para tareas, de **Unquoted Service Path**: la
resolución del nombre es **ambigua/escribible**. MITRE **T1053.005 / T1574.007 (Path Interception)**.

## Uso
1. `setup-vulnerable.ps1` — (Admin) crea `LabMaintenance3` (SYSTEM) que ejecuta `cmd /c agentcheck.bat`
   con **Start in = `C:\LabBin`** (escribible por Users, vía COM). Crea `lowpriv`.
2. `enumerate.ps1`        — (lowpriv) lista **directorios del PATH escribibles** y tareas que resuelven
   su binario por nombre / con "Start in" escribible.
3. `exploit.ps1`         — (lowpriv) planta `C:\LabBin\agentcheck.bat` con el payload → al disparo → admin.
4. `cleanup.ps1`         — (Admin) borra la tarea, `C:\LabBin` y los usuarios.

## Diferencia con PoC1/PoC2
- **PoC1 (Vía A):** escribible el **fichero** referenciado (lo modificas).
- **PoC2 (Vía B):** escribible la **tarea** (cambias su acción).
- **PoC3 (Vía C):** escribible la **ruta de búsqueda** que resuelve el binario (lo **plantas** tú; el
  fichero no preexiste). Mismo principio que rutas **sin comillas** y **directorios del PATH escribibles**.

## Defensa
Referenciar binarios con **ruta completa y entre comillas**; no usar directorios escribibles como
"Start in" ni en el PATH del sistema. winPEAS/PrivescCheck marcan PATH escribible y unquoted paths.
