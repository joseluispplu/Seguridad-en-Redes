# Laboratorio — Autologon credentials (contraseña en claro en el registro)

PoC de escalada/robo de credenciales por **inicio de sesión automático** que guarda la
contraseña **EN CLARO** en el registro (MITRE **T1552.002 — Credentials in Registry**).
VM de Windows **aislada**. Solo educativo.

## Técnica
Cuando se configura el *autologon* de Windows, el usuario y la contraseña se almacenan en
`HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon`
(`AutoAdminLogon`, `DefaultUserName`, `DefaultPassword`). Esa clave es **legible por cualquier
usuario**, así que un usuario sin privilegios puede leer la contraseña en claro de la cuenta de
autologon. Si esa cuenta es administradora, ya tenemos credenciales de admin.

## Uso
1. `setup-vulnerable.ps1`  — (Admin) crea `labadmin` (admin) y `lowpriv`/`Lab12345!`, y configura
   el autologon con la contraseña en claro de `labadmin`.
2. `enumerate.ps1`         — (lowpriv) **detecta** y muestra las credenciales de autologon en claro.
3. `exploit.ps1`           — (lowpriv) recupera la contraseña de admin y la usa (tarea programada
   como `labadmin` con privilegios elevados) → crea `pwned`/`P@ssw0rd123!` en administradores.
4. `cleanup.ps1`           — (Admin) quita el autologon, borra la contraseña y los usuarios.

## Enumeración (¿es vulnerable?)
- `enumerate.ps1` (incluido) lee Winlogon y marca [VULNERABLE] si hay `DefaultPassword`.
- Automático: **winPEAS** (sección 'Autologon') / **PrivescCheck**.
- Manual: `reg query "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon" /v DefaultPassword`.

## Detección / defensa
- No usar autologon; si es imprescindible, usar **Sysinternals Autologon** (cifra la contraseña en
  LSA, no en claro) y nunca con una cuenta administradora.
- Auditar/vaciar `DefaultPassword`; mínimo privilegio en la cuenta de inicio automático.
