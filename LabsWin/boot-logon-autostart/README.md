# Laboratorio — Boot / Logon Autostart Execution

PoC de escalada **LOCAL** (y persistencia) por **entradas de autoarranque escribibles**, en una VM de
Windows **aislada** (MITRE **T1547.001**). Solo educativo.

> **Windows puro, NO Active Directory:** se abusan claves/carpetas LOCALES de autoarranque; la
> escalada ocurre en la propia máquina cuando un usuario con más privilegios inicia sesión.

## Técnica
Las claves **`Run`/`RunOnce`** (HKLM y HKCU) y la carpeta **Inicio (Startup)** ejecutan programas al
**iniciar sesión / arrancar**. Una entrada a nivel **máquina** (`HKLM\...\Run`) se ejecuta para
**cada usuario que inicia sesión, en su contexto**. Si el **destino** de una entrada (un script/exe)
está en una **carpeta escribible** por usuarios normales —o la propia clave `Run` es escribible— un
usuario sin privilegios puede **reescribir el payload**; cuando un **admin** inicia sesión, se ejecuta
**como admin** → escalada (y persistencia).

## Uso
1. `setup-vulnerable.ps1` — (Admin) crea `HKLM\...\Run\LabAutostart` → `C:\Scripts\autostart.bat` y
   deja `C:\Scripts` **escribible por Users**. Crea `lowpriv` / `Lab12345!`.
2. `enumerate.ps1`        — (lowpriv) lista Run/RunOnce/Startup y **marca `[ESCRIBIBLE]`** los destinos
   que puede reescribir.
3. `exploit.ps1`         — (lowpriv) reescribe `autostart.bat` con un payload (crea admin `pwned`).
   Disparo: cuando un **usuario privilegiado** inicia sesión.
4. `cleanup.ps1`        — (Admin) borra la entrada `Run`, el script, `pwned` y `lowpriv`.

No requiere herramienta externa (built-ins).

## Variantes (mencionadas)
- Clave `Run`/`RunOnce` con **DACL débil** (añadir un valor nuevo, no solo reescribir el destino).
- **Carpeta Startup** de "All Users" escribible.
- `Winlogon\Userinit` / `Shell`, `Image File Execution Options` (debugger) — autoarranques que corren
  como **SYSTEM**.

## Detección / defensa
- Permisos correctos en carpetas/binarios referenciados por autoarranques (no escribibles por Users).
- Autoruns (Sysinternals) / winPEAS / PrivescCheck listan y marcan autoarranques abusables.
- Auditar escrituras en claves `Run`/`RunOnce` y en la carpeta Startup.
