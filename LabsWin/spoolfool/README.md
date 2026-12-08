# Laboratorio — SpoolFool (CVE-2022-21999)

PoC de escalada **LOCAL** abusando del **Print Spooler**, en una VM de Windows **aislada**. Solo
educativo.

> **Encaje:** va en **Tema 4.4 (escalada de privilegios en Windows)** — es privesc **puramente local**: el Print
> Spooler corre como **SYSTEM**. (Es el "sucesor" de PrintNightmare: distinto bug, parcheado en
> febrero-2022.)

## Técnica
El Print Spooler permite fijar el **`SpoolDirectory`** de una impresora a una **ruta arbitraria**
(`SetPrinter`, nivel 2) **sin validarla**. Como el spooler corre como **SYSTEM**, se consigue:
1. **Creación de un directorio arbitrario** como SYSTEM (incluso bajo rutas protegidas).
2. **Plantar una DLL** en una ruta donde el spooler la cargue (DLL hijack).
3. El spooler la carga → **ejecución como SYSTEM**.

> A diferencia de **PrintNightmare** (abuso de `RpcAddPrinterDriverEx` / Point-and-Print), SpoolFool
> explota la escritura arbitraria vía `SpoolDirectory`. Sigue funcionando tras parchear PrintNightmare.

## Uso
1. `setup-vulnerable.ps1` — (Admin) asegura el **Spooler activo** y crea `lowpriv` / `Lab12345!`.
2. `enumerate.ps1`        — (lowpriv) comprueba el Spooler y la carpeta de drivers objetivo.
3. `exploit.ps1`         — (lowpriv) guía: `SpoolFool.exe -dll <ruta>` (la DLL se carga como SYSTEM).
4. `cleanup.ps1`        — (Admin) reinicia el Spooler, borra la impresora/DLL del exploit y el usuario.

## Herramientas (las descarga el alumno, NO se empaqueta)
- **SpoolFool** — github.com/ly4k/SpoolFool (binario + DLL de ejemplo).

## Detección / defensa
- **Parche de febrero-2022** (CVE-2022-21999).
- Deshabilitar el **Print Spooler** donde no se necesite.
- Vigilar creación de directorios/DLL bajo `C:\Windows\System32\spool\drivers` y eventos del
  Microsoft-Windows-PrintService/Operational.
