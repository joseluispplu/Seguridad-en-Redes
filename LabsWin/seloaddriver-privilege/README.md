# Laboratorio — SeLoadDriverPrivilege

PoC de escalada **LOCAL** por abuso de **SeLoadDriverPrivilege**, en una VM de Windows **aislada**.
Solo educativo.

> **Windows puro, NO Active Directory:** privilegio del token local; el abuso (cargar un driver) es en
> la propia máquina.

## Técnica
`SeLoadDriverPrivilege` permite **cargar drivers en el kernel** mediante `NtLoadDriver` (sin pasar por
el SCM). La explotación clásica:

1. Crear una entrada de driver en `HKCU\System\CurrentControlSet\<X>` (`ImagePath` = `\??\C:\...\Capcom.sys`).
2. Llamar a `NtLoadDriver` (lo hace `EoPLoadDriver.exe`) usando tu privilegio.
3. **Capcom.sys** es un driver **legítimo y firmado** (pasa el DSE de x64) pero **vulnerable**: su IOCTL
   permite ejecutar **shellcode en kernel** → `ExploitCapcom.exe` lanza un `cmd` como **SYSTEM**.

> En x64 el driver a cargar debe estar **firmado**: por eso se usa un driver firmado-pero-vulnerable
> (Capcom), no uno propio. Es la vía más "de exploit" de los privilegios de token.

## Uso
1. `setup-vulnerable.ps1` — (Admin) crea `lowpriv` / `Lab12345!` y le concede **SeLoadDriverPrivilege**.
2. *(entrar como `lowpriv` **por WinRM** —`evil-winrm` o `Enter-PSSession localhost`—: en la consola UAC le da un token filtrado sin el privilegio; el setup ya lo mete en *Usuarios de administración remota*)*
3. `enumerate.ps1`        — (lowpriv) confirma el privilegio.
4. `exploit.ps1`         — (lowpriv) guía: `EoPLoadDriver` carga `Capcom.sys` → `ExploitCapcom` → SYSTEM.
5. `cleanup.ps1`        — (Admin) revoca el privilegio, descarga el driver y borra la clave/usuario.

## Herramientas (las aporta el alumno, NO se empaquetan)
- **EoPLoadDriver.exe** — github.com/TarlogicSecurity/EoPLoadDriver
- **Capcom.sys** (driver firmado vulnerable) + **ExploitCapcom.exe** — github.com/tandasat/ExploitCapcom

## Detección / defensa
- Quitar **SeLoadDriverPrivilege** a usuarios no-admin (lo más efectivo).
- **HVCI / Memory Integrity** y la **lista de bloqueo de drivers vulnerables** de Microsoft frenan
  Capcom y similares (BYOVD). Auditar `NtLoadDriver` y cargas de drivers no estándar.
