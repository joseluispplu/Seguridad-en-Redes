# Laboratorio — Weak Registry Permissions

PoC de escalada de privilegios por **permisos débiles en la clave de registro de un servicio**,
en una VM de Windows **aislada** (Windows 10/11 o Server). Solo con fines educativos.

## Técnica
Cada servicio se define en `HKLM\SYSTEM\CurrentControlSet\Services\<svc>`. El valor `ImagePath`
indica qué binario ejecuta el Service Control Manager (como **LocalSystem**).

Si la **DACL de esa clave** permite a un usuario sin privilegios **escribir** (`KEY_SET_VALUE`),
ese usuario puede reescribir `ImagePath` y apuntarlo a un binario propio. Al arrancar el
servicio (reboot o `sc start`), Windows ejecuta el binario malicioso **como SYSTEM**.

## Uso
1. `setup-vulnerable.ps1`  — como **Administrador**. Crea el servicio `WeakRegSvc` y debilita la
   DACL de su clave (Users -> Control total). Opcional: usuario `lowpriv` / `Lab12345!`.
2. `exploit.ps1`           — como **lowpriv**. Compila el payload en `C:\Users\Public\Common.exe`,
   reescribe `ImagePath` con `reg add` y dispara el servicio.
   Resultado: usuario `pwned` / `P@ssw0rd123!` en administradores.
3. `cleanup.ps1`           — como **Administrador**. Borra servicio, carpeta, payload y usuarios.

> El servicio dará error 1053 (el payload no es un servicio real), pero el binario se ejecuta
> igualmente antes de fallar: basta para crear el admin.

## Detección / defensa
- Auditar la DACL de las claves de servicios:
  ```powershell
  Get-Acl 'HKLM:\SYSTEM\CurrentControlSet\Services\<svc>' | Format-List
  ```
- winPEAS / PrivescCheck / `accesschk.exe -kvuqsw hklm\System\CurrentControlSet\Services`
  marcan las claves escribibles por usuarios sin privilegios.
- Principio de mínimo privilegio: solo SYSTEM/Administradores deben tener escritura sobre la clave.
