# Laboratorio — Escritura arbitraria con una unión (junction) → DLL de SYSTEM

PoC de escalada **local** en una VM de Windows **aislada**. Solo educativo. Es el ejercicio «escritura
arbitraria con una unión» del **Tema 4.4**, en versión de VM suelta con `lowpriv`.

## La idea
- Una tarea de **SYSTEM** copia cada minuto lo que hay en `C:\Apps\Plantillas` a `C:\Apps\Destino`.
- `C:\Apps` es **modificable por Usuarios**: `lowpriv` borra `Destino` (vacía) y crea en su lugar una
  **unión** (`mklink /J`, no pide privilegios) hacia `C:\Windows\System32`.
- Al minuto, **SYSTEM** escribe nuestra DLL en `System32`: tenemos **escritura arbitraria**.
- Para convertirla en ejecución se usa una DLL que un servicio de SYSTEM busca y **no existe**:
  `WptsExtensions.dll`, que carga el **Programador de tareas** al arrancar (tras reiniciar).

## Requisitos
- La DLL: `wpts.c` (en esta carpeta) compilada en Kali:
  `x86_64-w64-mingw32-gcc wpts.c -shared -o WptsExtensions.dll`. Añade a `lowpriv` al grupo
  Administradores (por SID, vale en español o en inglés).
- **Haz una instantánea** antes: se escribe en `System32`.

## Uso
1. `setup-vulnerable.ps1` — (Admin) crea `C:\Apps`, le da Modificar a Usuarios, la tarea `CorpPlantillas`
   y `lowpriv` / `Lab12345!`.
2. `enumerate.ps1`        — (lowpriv) enseña la tarea, la ACL de `C:\Apps` y que `System32` no es escribible.
3. `exploit.ps1`          — (lowpriv) deja la DLL en `Plantillas`, crea la unión, espera a la tarea y
   comprueba que la DLL está en `System32`. Después: **reiniciar**.
4. `cleanup.ps1`          — (Admin) borra la tarea, la unión (sin seguirla), la DLL y el usuario.

> **Cuidado al limpiar a mano:** en Windows PowerShell 5.1, `Remove-Item -Recurse` sobre una carpeta que
> contiene una unión **entra en ella y borra el destino**. Quita la unión con `cmd /c rmdir`.

## Detección / defensa
- Una tarea privilegiada nunca debe escribir en rutas que un usuario puede borrar o sustituir.
- Vigilar la creación de uniones y puntos de reanálisis en carpetas usadas por procesos de SYSTEM
  (Sysmon 11/23, `fsutil reparsepoint query`).
- DLL nuevas en `System32` que no son de Windows (firma, Sysmon 7 al cargarse).
