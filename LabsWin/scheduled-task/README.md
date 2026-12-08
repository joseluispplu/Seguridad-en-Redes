# Laboratorio — Scheduled Task / Job (3 vías)

Escalada por **tareas programadas que corren como SYSTEM** (MITRE **T1053.005**), en tres
malas configuraciones distintas, cada una en su subcarpeta autocontenida. VM aislada, solo educativo.

| PoC | Vía | Qué es escribible | Exploit |
|-----|-----|-------------------|---------|
| **`poc1-writable-script/`** | A | el **script/exe** que la tarea ejecuta | modificar el `.bat` |
| **`poc2-writable-task-acl/`** | B | la **DACL de la tarea** (su definición) | `schtasks /change /tr` |
| **`poc3-writable-searchpath/`** | C | la **ruta de búsqueda / "Start in"** que resuelve el binario | plantar el binario |

Cada subcarpeta tiene `setup-vulnerable.ps1` · `enumerate.ps1` · `exploit.ps1` · `cleanup.ps1` · `README.md`.
Usuario de prácticas: `lowpriv` / `Lab12345!`.

## Idea común
El Programador de Tareas ejecuta acciones como **SYSTEM**. Basta **un** punto escribible en la cadena
—el fichero (A), la propia tarea (B) o cómo se resuelve su binario (C)— para que un usuario sin
privilegios consiga ejecución como SYSTEM.

## Defensa
Permisos correctos en scripts/carpetas; **DACL de tareas** solo admin; binarios con **ruta completa
entre comillas** y sin directorios escribibles en PATH/"Start in". winPEAS / PrivescCheck marcan las tres.
