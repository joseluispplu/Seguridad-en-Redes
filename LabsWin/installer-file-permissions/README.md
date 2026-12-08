# Laboratorio — Executable Installer File Permissions Weakness

PoC de escalada por **permisos débiles sobre un ejecutable que corre con privilegios**
(MITRE **T1574.005**), en una VM de Windows **aislada**. Solo con fines educativos.

## Técnica
Muchos instaladores / actualizadores se ejecutan con privilegios elevados (como SYSTEM, vía un
servicio o una **tarea programada**). Si el **fichero .exe** que lanzan —o su carpeta— tiene
permisos débiles y un usuario sin privilegios puede **sobrescribirlo**, el atacante reemplaza el
binario legítimo por uno malicioso. En la siguiente ejecución (programada o al instalar/actualizar),
el proceso privilegiado ejecuta el binario del atacante → **SYSTEM**.

> Relación con otras técnicas: comparte idea con DLL Hijacking (reemplazas algo que un proceso
> privilegiado cargará), pero aquí se sustituye **el propio ejecutable**, no una DLL. Diferencia
> con Unquoted/Weak Service: no se toca el binPath ni la ruta; se aprovecha la ACL del fichero.

## Uso
1. `setup-vulnerable.ps1`  — (Admin) crea `C:\Program Files\MyUpdater\updater.exe` con permisos
   débiles (Users: Modify) y una tarea `MyUpdater` que lo corre como SYSTEM cada minuto.
   Opcional: usuario `lowpriv` / `Lab12345!`.
2. `exploit.ps1`           — (lowpriv) compila `evil.exe`, **sobrescribe** `updater.exe` y espera
   a que la tarea se dispare. Resultado: `pwned` / `P@ssw0rd123!` en administradores.
3. `cleanup.ps1`           — (Admin) borra la tarea, la carpeta y los usuarios.

## Detección / defensa
- winPEAS / PrivescCheck (busca .exe escribibles ejecutados por servicios/tareas privilegiadas).
- `icacls` sobre los binarios de instaladores/actualizadores en `C:\Program Files`.
- Mínimo privilegio en archivos y carpetas; firmar binarios; ejecutar actualizadores desde rutas
  no escribibles por usuarios.
