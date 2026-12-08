# Laboratorio — SeDebugPrivilege

PoC de escalada **LOCAL** por abuso de **SeDebugPrivilege**, en una VM de Windows **aislada**. Solo
educativo.

> **Windows puro, NO Active Directory:** es un **privilegio del token local**. El abuso ocurre en la
> propia máquina, exista o no dominio.

## Técnica
`SeDebugPrivilege` permite **abrir cualquier proceso** del sistema (incluidos los de `SYSTEM`),
saltándose su ACL. Con él, un usuario puede:
- **Volcar LSASS** y extraer credenciales (hashes/tickets) de cuentas privilegiadas → PtH.
- **Inyectar** código o **robar el token** de un proceso `SYSTEM` (p. ej. `winlogon.exe`) → shell SYSTEM.

Lo tienen los **Administradores** por defecto; el `setup` **simula el foothold** concediéndoselo a
`lowpriv` (no es la configuración por defecto de un usuario normal). Aunque `whoami /priv` lo muestre
como *Disabled*, el propio proceso puede **habilitarlo** (no descartar privilegios "deshabilitados").

## Uso
1. `setup-vulnerable.ps1` — (Admin) crea `lowpriv` / `Lab12345!` y le concede **SeDebugPrivilege** (secedit).
2. *(entrar como `lowpriv` **por WinRM** —`evil-winrm` o `Enter-PSSession localhost`—: en la consola UAC le da un token filtrado sin el privilegio; el setup ya lo mete en *Usuarios de administración remota*)*
3. `enumerate.ps1`        — (lowpriv) confirma el privilegio y lista procesos SYSTEM objetivo.
4. `exploit.ps1`         — (lowpriv) guía: **(A)** volcar LSASS (procdump+mimikatz) o **(B)** robar el
   token de `winlogon` (Invoke-TokenManipulation / `getsystem`) → SYSTEM.
5. `cleanup.ps1`        — (Admin) revoca el privilegio, borra el dump y el usuario.

## Herramientas (las descarga el alumno, NO se empaquetan)
- **procdump** (Sysinternals) + **mimikatz** (`sekurlsa::logonpasswords`).
- **Invoke-TokenManipulation.ps1** (PowerSploit) o Metasploit `getsystem`/`migrate`.

## Detección / defensa
- Restringir **SeDebugPrivilege** solo a Administradores (User Rights Assignment).
- Protección de LSASS: **RunAsPPL** (LSA Protection) y **Credential Guard** dificultan el volcado.
- EDR alerta sobre `OpenProcess` a LSASS y manipulación de tokens; auditar el derecho "Debug programs".
