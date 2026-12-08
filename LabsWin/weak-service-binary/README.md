# Laboratorio — Ejecutable de servicio inseguro (Service Binary Permissions)

PoC de escalada por **permisos débiles sobre el binario .exe de un servicio**
(MITRE **T1574.010**), en una VM de Windows **aislada**. Solo con fines educativos.

Es la **segunda variante** de "servicios con permisos débiles":
- Variante 1 (DACL del objeto servicio → `sc config`): ver `labs/weak-services-permissions/`.
- **Variante 2 (este lab): el fichero .exe del servicio es sobrescribible.**

## Técnica
Un servicio corre como **LocalSystem** y ejecuta un binario (p. ej.
`C:\Program Files\WeakBin Service\service.exe`). Si la **ACL de ese fichero** permite a un usuario
sin privilegios **sobrescribirlo**, el atacante reemplaza el .exe por uno malicioso. Al
reiniciar el servicio (o al arrancar la VM), Windows ejecuta el binario del atacante como **SYSTEM**.

> No confundir: la ruta va bien entrecomillada (no es Unquoted) y no se toca la config (no es
> SERVICE_CHANGE_CONFIG) ni la clave de registro (no es Weak Registry). El fallo es **la ACL del
> propio fichero .exe**.

## Uso
1. `setup-vulnerable.ps1`  — (Admin) crea `WeakBinSvc`, su binario con permisos débiles
   (Users: Modify) y, opcional, el usuario `lowpriv` / `Lab12345!`.
2. `exploit.ps1`           — (lowpriv) compila `evil.exe`, **sobrescribe** el binario del servicio
   y lo arranca. Resultado: `pwned` / `P@ssw0rd123!` en administradores.
3. `cleanup.ps1`           — (Admin) borra servicio, carpeta y usuarios.

## Detección / defensa
- `icacls` sobre los binarios de servicios en `C:\Program Files`.
- winPEAS / PrivescCheck / `accesschk.exe -quvw "Authenticated Users" "C:\ruta\service.exe"`.
- Mínimo privilegio sobre los ficheros; instalar servicios en rutas no escribibles por usuarios.
