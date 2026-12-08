# Laboratorio — SeRestorePrivilege

PoC de escalada **LOCAL** por abuso de **SeRestorePrivilege**, en una VM de Windows **aislada**. Solo
educativo.

> **Windows puro, NO Active Directory:** privilegio del token local; el abuso es en la propia máquina.

## Técnica
`SeRestorePrivilege` permite **escribir cualquier fichero o clave de registro saltándose la ACL**
(semántica de *restore*), siempre que el privilegio esté **habilitado en el proceso** y el objeto se
abra con la bandera adecuada (`FILE_FLAG_BACKUP_SEMANTICS` / `RegRestoreKey` / `REG_OPTION_BACKUP_RESTORE`).
Es el **gemelo de SeBackup** (lectura) pero para **escritura**. Vías a SYSTEM:
- **Image Hijack de `Utilman.exe`** (o `sethc.exe`): sobreescribirlo con `cmd.exe`; en la pantalla de
  bloqueo, el botón de Accesibilidad lo lanza como **SYSTEM**.
- **Reapuntar el `ImagePath`** de un servicio (clave protegida) a tu payload → reiniciar → SYSTEM.

> Un `Copy-Item` normal **no** vale: hay que **habilitar** el privilegio y escribir con semántica
> restore (por eso se usa una herramienta externa).

## Uso
1. `setup-vulnerable.ps1` — (Admin) crea `lowpriv`, le concede **SeRestorePrivilege** y **respalda
   `Utilman.exe`**.
2. *(entrar como `lowpriv` **por WinRM** —`evil-winrm` o `Enter-PSSession localhost`—: en la consola UAC le da un token filtrado sin el privilegio; el setup ya lo mete en *Usuarios de administración remota*)*
3. `enumerate.ps1`        — (lowpriv) confirma el privilegio y los objetivos típicos.
4. `exploit.ps1`         — (lowpriv) guía: **(A)** Image Hijack de Utilman, **(B)** clave de servicio,
   **(C)** `SeRestorePrivilegeCmdLets`.
5. `cleanup.ps1`        — (Admin) revoca el privilegio, **restaura `Utilman.exe`** y borra el usuario.

## Herramientas (las descarga el alumno, NO se empaquetan)
- **SeRestoreAbuse.exe** (github) — habilita el privilegio y escribe el objetivo.
- **SeRestorePrivilegeCmdLets.dll** (Giuliano Testa) — `Set-SeRestorePrivilege` + escritura.

## Detección / defensa
- Limitar **SeRestorePrivilege** a Administradores; tratar *Backup Operators* como cuasi-admin.
- Vigilar escrituras en `System32` (Utilman/sethc) y cambios de `ImagePath` de servicios.
- winPEAS / PrivescCheck marcan tokens con SeRestore/SeBackup en usuarios no-admin.
