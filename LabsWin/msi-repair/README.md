# Laboratorio — Reparación de un MSI (custom action como SYSTEM)

PoC de escalada **local** en una VM de Windows **aislada**. Solo educativo. Es el ejercicio «reparar un MSI
para ser SYSTEM» del **Tema 4.4**, en versión de VM suelta con `lowpriv`.

## La idea
- Un paquete MSI instalado **para todo el equipo** se puede **reparar** sin ser administrador
  (`msiexec /fa {ProductCode}`). La copia del paquete queda en `C:\Windows\Installer`.
- Si el paquete tiene una *custom action* **diferida y sin suplantación** (`Impersonate="no"`, tipo con
  `0x800`), en la reparación se ejecuta **como SYSTEM**.
- Aquí la acción lanza `C:\ProgramData\CorpAgent\check.bat`, que **no existe**. `C:\ProgramData` deja a
  cualquier usuario **crear** carpetas: `lowpriv` crea el `.bat` y lanza la reparación.

## Requisitos
- **WiX Toolset 3.14** en binarios (`wix314-binaries.zip`, de GitHub `wixtoolset/wix3`), descomprimido en
  `C:\wix` (o pásalo con `-WixDir`). Necesita .NET Framework 3.5 activado.
- Windows sin el parche de **septiembre de 2024** (CVE-2024-38014): desde entonces la reparación de un
  paquete de equipo pide UAC. La ISO de la asignatura (19044.1288) es anterior.

## Uso
1. `setup-vulnerable.ps1` — (Admin) compila `CorpAgent.msi` con WiX, lo instala y crea `lowpriv` / `Lab12345!`.
2. `enumerate.ps1`        — (lowpriv) busca en `C:\Windows\Installer` acciones diferidas sin suplantación y
   enseña el *ProductCode* de CorpAgent.
3. `exploit.ps1`          — (lowpriv) crea `check.bat` y lanza `msiexec /fa` → `lowpriv` en Administradores.
4. `cleanup.ps1`          — (Admin) desinstala CorpAgent, borra la carpeta y el usuario.

## Detección / defensa
- Revisar los paquetes propios: ninguna *custom action* con `Impersonate="no"` que ejecute algo de una ruta
  escribible por usuarios (ni que dependa de ficheros que aún no existen).
- Parche de septiembre de 2024 (UAC en reparaciones). Eventos 1035/11728 de **MsiInstaller** en el registro
  de Aplicación al reparar.
- Herramientas: `lessmsi`, **msi_search** (Mandiant) para auditar `C:\Windows\Installer`.

> Nada probado fuera de Windows (entorno macOS): verificar en la VM.
