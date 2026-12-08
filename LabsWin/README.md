# LabsWin: escalada de privilegios local en Windows (Tema 4.4)

Pruebas de concepto **educativas** para un Windows 10 de laboratorio **aislado**. Úsalas solo en tus máquinas
virtuales, nunca en un equipo real.

Cada carpeta es una técnica del Tema 4.4 y casi todas siguen el mismo esquema:

| Fichero | Quién lo ejecuta | Qué hace |
|---|---|---|
| `README.md` | — | La idea, qué hace cada script y la defensa |
| `setup-vulnerable.ps1` | Administrador | Deja el fallo configurado |
| `enumerate.ps1` | El usuario sin privilegios | Comprueba que el fallo está ahí, como lo vería un atacante |
| `exploit.ps1` | El usuario sin privilegios | La escalada, paso a paso |
| `cleanup.ps1` | Administrador | Lo deja como estaba |

Las carpetas con subcarpetas `poc1-…`, `poc2-…` reúnen varias variantes de la misma técnica, cada una con su
propio README.

Antes de lanzar un script, **léelo**: son cortos. **Un fallo cada vez**: monta uno, practícalo y lánzale su
`cleanup.ps1` (o vuelve a la instantánea) antes del siguiente. Si se juntan varios, no sabrás cuál te ha dado
SYSTEM. Haz una instantánea antes de empezar, sobre todo con los que tocan `System32` o el kernel.

Las técnicas que usan el dominio (KrbRelayUp, S4U2self, GPP, WSUS, RemotePotato0) están en
[`LabsDC`](../LabsDC/).

## Privilegios del token

- [`token-impersonation`](token-impersonation/): `SeImpersonatePrivilege` y la familia Potato.
- [`localpotato`](localpotato/): LocalPotato (CVE-2023-21746) y secuestro de DLL.
- [`sebackup-privilege`](sebackup-privilege/), [`serestore-privilege`](serestore-privilege/),
  [`setakeownership-privilege`](setakeownership-privilege/), [`sedebug-privilege`](sedebug-privilege/),
  [`setcb-privilege`](setcb-privilege/), [`seloaddriver-privilege`](seloaddriver-privilege/),
  [`semanagevolume-privilege`](semanagevolume-privilege/).

## Servicios

- [`unquoted-service-path`](unquoted-service-path/): ruta sin comillas.
- [`weak-services-permissions`](weak-services-permissions/): DACL del servicio.
- [`weak-registry-permissions`](weak-registry-permissions/): DACL de la clave del servicio.
- [`weak-service-binary`](weak-service-binary/): binario del servicio sobrescribible.
- [`installer-file-permissions`](installer-file-permissions/): ejecutable de un instalador o actualizador.

## DLL, tareas y autoarranque

- [`dll-hijacking`](dll-hijacking/): DLL fantasma en una carpeta escribible.
- [`scheduled-task`](scheduled-task/): tres vías con tareas programadas.
- [`boot-logon-autostart`](boot-logon-autostart/): claves `Run` y carpeta de inicio.

## Credenciales, UAC y directivas

- [`password-hunting`](password-hunting/): contraseñas en ficheros, historial y registro.
- [`autologon-credentials`](autologon-credentials/): autologon en claro.
- [`stored-credentials-runas`](stored-credentials-runas/): `runas /savecred`.
- [`uac-bypass`](uac-bypass/): de nivel medio a nivel alto.
- [`insecure-gui-application`](insecure-gui-application/): aplicaciones con interfaz que corren con privilegios.
- [`alwaysinstallelevated`](alwaysinstallelevated/): cualquier `.msi` como SYSTEM.

## Fallos sin parchear y primitivas de ficheros

- [`kernel-exploit`](kernel-exploit/): CVE públicos, BYOVD y HEVD.
- [`arbitrary-write-junction`](arbitrary-write-junction/): escritura de SYSTEM redirigida con una unión.
- [`msi-repair`](msi-repair/): acción personalizada de un MSI que se repara como SYSTEM.
- [`installerfiletakeover`](installerfiletakeover/): CVE-2021-41379 / CVE-2021-43883.
- [`hivenightmare`](hivenightmare/): CVE-2021-36934.
- [`printnightmare`](printnightmare/): CVE-2021-1675 / CVE-2021-34527.
- [`spoolfool`](spoolfool/): CVE-2022-21999.
