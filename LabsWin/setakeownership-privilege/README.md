# Laboratorio — SeTakeOwnershipPrivilege

PoC de escalada **LOCAL** por abuso de **SeTakeOwnershipPrivilege**, en una VM de Windows **aislada**.
Solo educativo.

> **Windows puro, NO Active Directory:** privilegio del token local; el abuso es en la propia máquina.

## Técnica
`SeTakeOwnershipPrivilege` permite **tomar la propiedad de cualquier objeto asegurable** (fichero,
clave de registro, servicio) sin tener permiso sobre él. Siendo **dueño** puedes **reescribir su DACL**,
concederte control total y **modificar el objeto**. Cadena a SYSTEM:

1. `takeown /f C:\Windows\System32\Utilman.exe` → te haces dueño.
2. `icacls Utilman.exe /grant lowpriv:F` → control total.
3. Reemplazas `Utilman.exe` por `cmd.exe`.
4. En la **pantalla de bloqueo**, el botón de **Accesibilidad** (Win+U) lanza `cmd` como **SYSTEM**.

> Esta vía se reproduce con **built-ins** (`takeown` + `icacls`): no necesita herramienta externa.
> (Alternativa: `sethc.exe` / Sticky Keys, pulsando Shift ×5 en la pantalla de bloqueo.)

## Uso
1. `setup-vulnerable.ps1` — (Admin) crea `lowpriv`, le concede **SeTakeOwnershipPrivilege** y **respalda
   `Utilman.exe`**.
2. *(entrar como `lowpriv` **por WinRM** —`evil-winrm` o `Enter-PSSession localhost`—: en la consola UAC le da un token filtrado sin el privilegio; el setup ya lo mete en *Usuarios de administración remota*)*
3. `enumerate.ps1`        — (lowpriv) confirma el privilegio y el propietario actual de `Utilman.exe`.
4. `exploit.ps1`         — (lowpriv) `takeown` → `icacls` → reemplazo → disparo en la pantalla de bloqueo.
5. `cleanup.ps1`        — (Admin) revoca el privilegio, **restaura `Utilman.exe`** (y su propiedad a
   `TrustedInstaller`) y borra el usuario.

## Detección / defensa
- Limitar **SeTakeOwnershipPrivilege** a Administradores (User Rights Assignment).
- Vigilar cambios de **propietario** y escrituras en `System32` (Utilman/sethc); habilitar
  auditoría de objetos. winPEAS / PrivescCheck marcan el privilegio en usuarios no-admin.
