# Laboratorio — SeTcbPrivilege

PoC de escalada **LOCAL** por abuso de **SeTcbPrivilege** ("Act as part of the operating system"),
en una VM de Windows **aislada**. Solo educativo.

> **Privilegio de token local:** el abuso ocurre en la propia máquina. En un escenario real el
> privilegio suele asignarse por error a un usuario de dominio vía **GPO** (Default Domain Policy →
> User Rights Assignment), y el atacante llega por **WinRM** (Evil-WinRM).

## Técnica
`SeTcbPrivilege` (SE_TCB_NAME) da al proceso membresía en la **Trusted Computing Base**. Permite:
- **Crear sesiones de logon** de cualquier cuenta con `LsaLogonUser` (incluido `SYSTEM`).
- **Impersonar cualquier token** sin restricción, sin importar su nivel de integridad.
- **Crear y arrancar servicios** (vía SCM) que ejecutan comandos como **SYSTEM**.

Es el token-privilege **más peligroso**: convierte una sola mala asignación en **admin local**
sin credenciales extra ni explotar ninguna CVE. Lo necesitan componentes como la **LSA**; ningún
usuario normal debería tenerlo.

## Uso
1. `setup-vulnerable.ps1` — (Admin) crea `lowpriv` / `Lab12345!` y le concede **SeTcbPrivilege** (secedit).
2. *(entrar como `lowpriv` **por WinRM** —`evil-winrm` o `Enter-PSSession localhost`—: en la consola UAC le da un token filtrado sin el privilegio; el setup ya lo mete en *Usuarios de administración remota*)*
3. `enumerate.ps1`        — (lowpriv) confirma `SeTcbPrivilege` y muestra que **NO** es admin aún.
4. `exploit.ps1`         — (lowpriv) guía: descargar **tcb.exe** y correr
   `.\tcb.exe "cmd /c net localgroup administrators lowpriv /add"` → admin local (servicio SYSTEM).
5. `cleanup.ps1`        — (Admin) revoca el privilegio, saca a `lowpriv` de Administradores y lo borra.

## Herramientas (las descarga el alumno, NO se empaquetan)
- **tcb-lpe / tcb.exe** (CharminDoge): `github.com/CharminDoge/tcb-lpe` (binario **sin firmar**).
- Acceso remoto: **Evil-WinRM** (si se practica el escenario de dominio).

## Detección / defensa
- **Nunca** asignar `SeTcbPrivilege` a usuarios; solo a cuentas de servicio que lo exijan.
  Auditar GPOs: `Get-GPOReport -All -ReportType XML | Select-String "SeTcbPrivilege"`.
- **Advanced Audit Policy → Sensitive Privilege Use**: Event **4672/4673** (uso de privilegio) y
  **7045** (servicio nuevo) del mismo origen = indicador fuerte de explotación tcb-lpe → correlar en SIEM.
- **WDAC** (Windows Defender Application Control) bloquea `tcb.exe` por ir **sin firmar**.
- Limitar la pertenencia a **Remote Management Users** (WinRM) a cuentas administrativas.

MITRE ATT&CK: **T1134** (Access Token Manipulation) · **T1068** (Exploitation for Privilege Escalation).
