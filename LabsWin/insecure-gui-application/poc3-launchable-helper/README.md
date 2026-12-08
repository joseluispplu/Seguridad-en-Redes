# PoC3 — Helper privilegiado que `lowpriv` puede disparar

El visor se registra como una **tarea programada que corre como SYSTEM**, pero con una **DACL
permisiva**: `Authenticated Users` tiene **lectura + ejecución**, así que **`lowpriv` puede arrancarla
bajo demanda** (`schtasks /run`). Tras dispararla, el breakout desde su `OpenFileDialog` da **SYSTEM**.
Aquí el alumno es **autónomo**: no necesita que un admin lance nada.

## La misconfiguración
La DACL aplicada a la tarea (vía el COM `RegisterTaskDefinition` con SDDL):

```
D:(A;;FA;;;BA)(A;;FA;;;SY)(A;;FRFX;;;AU)
```

`FRFX` para `AU` (Authenticated Users) = **GenericRead + GenericExecute** → permiso para **ejecutar**
la tarea. Por defecto una tarea `RU=SYSTEM` **solo la arrancan administradores**; conceder ejecución a
usuarios normales es el fallo.

## Uso
1. `setup-vulnerable.ps1` — (Admin) crea `lowpriv` y la tarea `LAB_GUI_Helper` (SYSTEM + DACL permisiva).
2. `exploit.ps1`          — (**lowpriv**) `schtasks /run /tn LAB_GUI_Helper` y guía del breakout.
3. `cleanup.ps1`          — (Admin) borra la tarea, cierra el visor y borra el usuario.

## Resultado esperado
`lowpriv` arranca el helper y, desde **Examinar… → barra de direcciones → `cmd.exe`**, obtiene una
shell **nt authority\system**.

## Detección / defensa
- `Get-ScheduledTask | ? { $_.Principal.UserId -match 'SYSTEM' }` y revisar quién puede ejecutarlas.
- Comparar la DACL de la tarea con la de una creada por defecto (los usuarios estándar **no** deben
  tener ejecución sobre tareas SYSTEM). winPEAS/PrivescCheck marcan tareas arrancables por usuarios.

> Session-0: igual que en PoC1, el visor SYSTEM puede no verse en la sesión del usuario. Reproducción
> fiable del visor SYSTEM: `PsExec64.exe -accepteula -s -i 1 powershell -File ..\vuln-viewer.ps1`.
> El valor del lab es la **DACL permisiva** que permite a `lowpriv` disparar un proceso SYSTEM.
