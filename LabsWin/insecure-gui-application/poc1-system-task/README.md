# PoC1 — GUI como SYSTEM en la sesión interactiva

El visor se lanza como **NT AUTHORITY\SYSTEM** mediante una **tarea programada** (`/RU SYSTEM /IT
/RL HIGHEST`) que intenta renderizarlo en la sesión del usuario. El breakout desde su `OpenFileDialog`
da una shell **SYSTEM**.

## Uso
1. `setup-vulnerable.ps1` — (Admin) crea `lowpriv` y la tarea `LAB_GUI_SystemViewer`, y la arranca.
2. `exploit.ps1`          — (lowpriv) guía del breakout: **Examinar… → barra de direcciones → `cmd.exe`**.
3. `cleanup.ps1`          — (Admin) borra la tarea, cierra el visor y borra el usuario.

## Resultado esperado
La shell del diálogo muestra `whoami` = **nt authority\system**.

## ⚠️ Session-0 isolation (importante)
Un proceso de **SYSTEM** corre normalmente en la **sesión 0**, cuyo escritorio **no es visible** para
el usuario. Con `/IT` la tarea intenta hacerse interactiva, pero según versión de Windows la ventana
**puede no aparecer**. Vía **fiable** para reproducir el visor SYSTEM en la consola interactiva:

```
PsExec64.exe -accepteula -s -i 1 powershell -ExecutionPolicy Bypass -File ..\vuln-viewer.ps1
```

(`-s` = SYSTEM, `-i 1` = sesión interactiva 1; Sysinternals, lo descarga el alumno). En el mundo real,
este escenario lo crea un **servicio de fabricante** que lanza su propia UI en la sesión del usuario
(antivirus, agentes, instaladores), no una tarea programada.

> Por eso **PoC2** (admin en el escritorio) y **PoC3** (helper arrancable por `lowpriv`) son las
> demostraciones más robustas; PoC1 ilustra el caso SYSTEM y su limitación real de sesión.
