# Laboratorio — Weak Service Permissions

PoC de escalada por **permisos débiles sobre el objeto del servicio** (su security descriptor),
en una VM de Windows **aislada**. Solo con fines educativos.

## Técnica
Cada servicio tiene un **security descriptor** (DACL). Si concede a un usuario sin privilegios el
permiso **SERVICE_CHANGE_CONFIG** (y arranque/parada), ese usuario puede **reconfigurar el
`binPath`** del servicio con `sc config` y apuntarlo a cualquier comando. Al reiniciar el
servicio, el SCM ejecuta ese comando como la cuenta del servicio (**LocalSystem**) → SYSTEM.

> Diferencia con *Weak Registry Permissions*: allí se abusa de la DACL de la **clave de registro**
> del servicio (escribir el valor `ImagePath`). Aquí se abusa de la DACL del **objeto servicio**
> (SERVICE_CHANGE_CONFIG) usando `sc config`. El efecto es el mismo.

## Uso
1. `setup-vulnerable.ps1`  — (Admin) crea `WeakSvc` y le pone una DACL débil (Authenticated Users
   con SERVICE_CHANGE_CONFIG/START/STOP). Opcional: usuario `lowpriv` / `Lab12345!`.
2. `exploit.ps1`           — (lowpriv) `sc config WeakSvc binPath= "cmd /c net user ..."`,
   reinicia el servicio. Resultado: `pwned` / `P@ssw0rd123!` en administradores.
3. `cleanup.ps1`           — (Admin) borra servicio y usuarios.

No requiere compilar nada.

## Detección / defensa
- `accesschk.exe -uwcqv "Authenticated Users" *`  /  `accesschk.exe -ucqv <svc>`
- winPEAS / PrivescCheck marcan servicios con `SERVICE_CHANGE_CONFIG` para usuarios normales.
- Revisar SDs con `sc sdshow <svc>`; aplicar mínimo privilegio (solo Admin/SYSTEM cambian config).
