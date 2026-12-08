# Laboratorio — InstallerFileTakeOver (CVE-2021-41379, variante)

PoC de escalada **local** en una VM de Windows **aislada**. Solo educativo. Es el ejercicio
«InstallerFileTakeOver» del **Tema 4.4**, en versión de VM suelta con `lowpriv`.

## La idea
- Un fallo del **propio Windows Installer**, no de una mala configuración: el parche de noviembre de 2021
  para CVE-2021-41379 no lo cerraba del todo y Abdelhamid Naceri publicó esta variante.
- El exploit lanza una instalación y una reversión de un MSI propio y, con un punto de reanálisis en el
  momento justo, hace que el servicio **msiserver** (SYSTEM) cambie la DACL de un fichero de sistema a favor
  del usuario.
- El fichero elegido es `elevation_service.exe` de **Microsoft Edge** (un servicio de SYSTEM que cualquiera
  puede arrancar): lo sustituye y lo arranca → consola de SYSTEM.

## Requisitos
- Windows sin el parche de **diciembre de 2021** (la ISO de la asignatura, 19044.1288, lo es: UBR < 1415).
- Microsoft Edge instalado con su servicio `MicrosoftEdgeElevationService`.
- `InstallerFileTakeOver.exe`: el repositorio original lo retiró GitHub; se compila de una copia pública
  (p. ej. `emtee40/InstallerFileTakeOver`) con Visual Studio. **No se empaqueta**.
- **Haz una instantánea**: el exploit sustituye un binario de Edge.

## Uso
1. `setup-vulnerable.ps1` — (Admin) comprueba versión y servicio de Edge; crea `lowpriv` / `Lab12345!`.
2. `enumerate.ps1`        — (lowpriv) UBR, servicio de Edge y DACL del binario.
3. `exploit.ps1`          — (lowpriv) lanza `InstallerFileTakeOver.exe` y dice qué comprobar.
4. `cleanup.ps1`          — (Admin) borra el usuario. **Lo demás, volviendo a la instantánea**.

## Detección / defensa
- Parche de diciembre de 2021.
- Eventos de **MsiInstaller** (1033/11707) con paquetes desconocidos lanzados por usuarios, y una
  reversión (1035) justo después.
- Cambio de DACL o de contenido en binarios de servicios (`elevation_service.exe` con el usuario en (F)).
