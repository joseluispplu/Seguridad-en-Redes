# Laboratorio — Stored Credentials (Runas /savecred)

PoC de escalada por **credenciales guardadas en el Administrador de credenciales** (MITRE
**T1555.004 — Windows Credential Manager** · uso con `runas /savecred`). VM de Windows
**aislada**. Solo educativo.

## Técnica
El Administrador de credenciales de Windows guarda credenciales por-usuario (login a sitios,
recursos de red, RDP, automatizaciones…). Si en el contexto de un usuario sin privilegios hay
**guardada la credencial de una cuenta administradora** (típico cuando alguien automatizó algo con
`runas /savecred` o `cmdkey`), el atacante la **reutiliza sin conocer la contraseña**:
```
cmdkey /list                                  # ¿qué hay guardado?
runas /savecred /user:EQUIPO\labadmin "cmd"   # shell como admin, NO pide password
```
`runas` crea un logon nuevo con el **token completo** de esa cuenta admin (no filtrado), así que el
proceso resultante es administrador de verdad.

## Uso
1. `setup-vulnerable.ps1`  — (Admin) crea `labadmin` (admin) y `lowpriv`/`Lab12345!`, y **siembra**
   la credencial de `labadmin` en el vault de `lowpriv` (vía tarea programada que corre como lowpriv,
   con target `Domain:interactive=<EQUIPO>\labadmin`, que es el que consulta `runas /savecred`).
2. `enumerate.ps1`         — (lowpriv) `cmdkey /list` → detecta credenciales reutilizables.
3. `exploit.ps1`           — (lowpriv) `runas /savecred /user:EQUIPO\labadmin <payload>` → crea
   `pwned`/`P@ssw0rd123!` en administradores, **sin pedir contraseña**.
4. `cleanup.ps1`           — (Admin) borra la credencial del vault y los usuarios.

## Enumeración (¿hay credenciales?)
- `enumerate.ps1` (incluido) lee `cmdkey /list`.
- Automático: **winPEAS** (Stored Credentials / Cmdkey), **PrivescCheck**.
- Manual: `cmdkey /list`  ·  `dir /a %APPDATA%\Microsoft\Credentials`  ·  `vaultcmd /listcreds:"Windows Credentials"`.

## Nota (verificar en VM)
La reutilización por `runas /savecred` depende de que el **target** de la credencial coincida
(`Domain:interactive=<EQUIPO>\<user>`). El `setup` lo siembra con ese nombre; si en tu build
`runas` pidiera la contraseña, ejecútalo una vez **como lowpriv** (ver nota en `setup-vulnerable.ps1`).
No se ha podido probar fuera de Windows.

## Detección / defensa
- No guardar credenciales de cuentas privilegiadas con `cmdkey` / `runas /savecred`.
- Auditar `cmdkey /list` y el Administrador de credenciales; usar gMSA / cuentas separadas.
- Mínimo privilegio; no reutilizar cuentas admin para tareas de usuario.
