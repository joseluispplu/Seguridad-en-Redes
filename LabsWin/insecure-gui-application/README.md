# Laboratorio — Insecure GUI Application

PoC de escalada por **aplicaciones GUI inseguras**: un programa con **interfaz gráfica que corre
con más privilegios que tú** (SYSTEM o administrador) y que **expone un diálogo común** (Abrir /
Guardar como / Examinar…, Ayuda → navegador, Imprimir…). Desde ese diálogo se hace **breakout** a
una shell que **hereda el token del proceso**. VM de Windows **aislada**. Solo educativo.

> **Matiz (como en *Token Impersonation*):** el visor del lab **no tiene un bug**. La vulnerabilidad
> es de **configuración/operación**: dejar un proceso GUI privilegiado **corriendo y accesible** a un
> usuario sin privilegios. El componente peligroso es el **OpenFileDialog**, no el código del visor.

## La app vulnerable (compartida)
`vuln-viewer.ps1` — un "Visor de logs corporativo" WinForms con un botón **Examinar…** que abre un
`OpenFileDialog`. Las 3 PoC lanzan **el mismo visor**; solo cambia **cómo obtiene privilegios y quién
lo arranca**. El título de la ventana muestra `[corriendo como: ...]` para que se vea el contexto.

## El breakout (común a las 3)
Con el diálogo **Examinar…** abierto:
1. En la **barra de direcciones** del diálogo escribe `cmd.exe` (o `powershell`) y pulsa **Enter**.
2. Alternativa: navega a `C:\Windows\System32`, **clic derecho** sobre `cmd.exe` → **Abrir**.
3. La shell resultante **hereda el token del visor** → privilegios elevados.

Otras variantes de la familia (mencionadas, no implementadas): enlaces de **Ayuda/Acerca de** que
abren el navegador (→ guardar como → `cmd`), botones de **Imprimir** (→ "Imprimir a fichero"), o
cualquier control que termine invocando `ShellExecute`.

## Las 3 PoC (cambia solo el vector del `setup`)
| PoC | Vector de privilegio / disparo | Shell del breakout |
|---|---|---|
| **`poc1-system-task/`** | Tarea programada `/RU SYSTEM /IT` que renderiza el visor en la sesión | **SYSTEM** |
| **`poc2-admin-desktop/`** | El `setup` deja el visor **elevado (admin)** abierto en el escritorio (precondición real) | **admin / High IL** |
| **`poc3-launchable-helper/`** | Tarea SYSTEM cuya DACL permite a **`lowpriv`** arrancarla bajo demanda | **SYSTEM** |

Cada PoC: `setup-vulnerable.ps1` (Admin) · `exploit.ps1` (guía de breakout, es **interactiva**) ·
`cleanup.ps1` (Admin). Usuario de prácticas: `lowpriv` / `Lab12345!`.

> **Naturaleza interactiva:** al ser una GUI, `exploit.ps1` **no hace clics**: prepara/arranca el
> escenario e imprime los pasos del breakout. El alumno los reproduce en la ventana.

> **Session-0 isolation (PoC1 y PoC3):** un proceso de **SYSTEM** suele ejecutarse en la **sesión 0**,
> cuyo escritorio **no es visible**. Si la ventana no aparece, reproduce el visor SYSTEM de forma fiable
> en la consola interactiva con **PsExec**: `PsExec64.exe -accepteula -s -i 1 powershell -ExecutionPolicy
> Bypass -File vuln-viewer.ps1` (Sysinternals; lo descarga el alumno). En el mundo real, este escenario
> lo crea un **servicio de fabricante** que lanza su UI en la sesión del usuario.

## Detección / defensa
- No dejar GUIs privilegiadas accesibles a usuarios estándar; no correr UIs como SYSTEM.
- Si una app debe elevar, que **no exponga** diálogos comunes ni navegación de ficheros.
- Auditar tareas programadas `RU=SYSTEM` con `AllowDemandStart` y DACL permisiva (PoC3):
  `Get-ScheduledTask | ? { $_.Principal.UserId -match 'SYSTEM' }` y revisar su seguridad.
- winPEAS/PrivescCheck marcan procesos elevados con ventana visible y tareas arrancables por usuarios.

> Nada probado fuera de Windows (entorno macOS): verificar en VM. PoC2 y PoC3 son robustas; PoC1
> depende de la sesión (ver nota de session-0).
