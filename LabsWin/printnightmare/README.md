# Laboratorio — PrintNightmare (CVE-2021-34527 / CVE-2021-1675)

PoC de escalada **LOCAL** (y, en DCs, RCE) abusando del **Print Spooler**, en una VM de Windows
**aislada**. Solo educativo.

> **Encaje:** va en **Tema 4.4 (escalada de privilegios en Windows)** porque el primitivo es **local**: el servicio
> Print Spooler corre como **SYSTEM** en cualquier host. (En un DC la misma vuln sirve también como
> RCE/movimiento lateral — se menciona, pero el lab la trata como privesc local.)

## Técnica
El **Print Spooler** (SYSTEM) expone `RpcAddPrinterDriverEx`, que permite **añadir un driver de
impresora**. Un usuario sin privilegios puede registrar un **driver malicioso** (una DLL) y forzar a
que el spooler la **cargue como SYSTEM** → ejecución de código como SYSTEM. La mala configuración de
**Point-and-Print** (`NoWarningNoElevationOnInstall=1`) reactiva el abuso aun en sistemas parcheados.

## Uso
1. `setup-vulnerable.ps1` — (Admin) asegura el **Spooler activo**, fija la clave **Point-and-Print**
   (sin aviso/elevación) y crea `lowpriv` / `Lab12345!`.
2. `enumerate.ps1`        — (lowpriv) comprueba el Spooler y la clave Point-and-Print.
3. `exploit.ps1`         — (lowpriv) guía: **(A)** `Invoke-Nightmare` (añade admin local vía driver),
   **(B)** `CVE-2021-1675.py` (Impacket, DLL servida por SMB).
4. `cleanup.ps1`        — (Admin) revierte Point-and-Print, reinicia el Spooler y borra usuarios.

## Herramientas (las descarga el alumno, NO se empaquetan)
- **Invoke-Nightmare** (`cve-2021-1675.ps1`) — github.com/calebstewart/CVE-2021-1675
- **CVE-2021-1675.py** (Impacket) — github.com/cube0x0/CVE-2021-1675

## Detección / defensa
- **Parche** de Microsoft (jul-2021) + Point-and-Print con `NoWarningNoElevationOnInstall=0` y
  restringir la instalación de drivers a administradores (`RestrictDriverInstallationToAdministrators=1`).
- Deshabilitar el **Print Spooler** donde no se necesite (sobre todo en DCs).
- Auditar eventos del Spooler (Microsoft-Windows-PrintService/Operational, ID 808/316).
