# Laboratorio — HiveNightmare / SeriousSAM (CVE-2021-36934)

PoC de escalada **LOCAL** por **ACL permisiva sobre las hives del registro** (`SAM`/`SYSTEM`/`SECURITY`),
en una VM de Windows **aislada**. Solo educativo.

> **Técnica de un Windows independiente, NO de dominio:** se abusan ficheros LOCALES y se obtienen
> hashes de cuentas LOCALES. No hay AD de por medio (aunque luego un hash sirva para moverse).

## Técnica
Las hives `C:\Windows\System32\config\{SAM,SYSTEM,SECURITY}` solo deberían ser legibles por
`SYSTEM`/`Administradores`. Por el bug (Win10 1809+ antes del parche de jul-2021) tenían una **ACL que
concedía lectura a `BUILTIN\Users`**. Los ficheros **vivos están bloqueados**, pero las **instantáneas
de volumen (VSS)** contienen copias con la **misma ACL** → un usuario sin privilegios:

1. Lee la `SAM` desde una shadow copy:
   `\\?\GLOBALROOT\Device\HarddiskVolumeShadowCopyN\Windows\System32\config\SAM`
2. Vuelca **offline** los hashes de cuentas locales (con `SYSTEM` para descifrar el bootkey).
3. Con el hash del **Administrador local** → **Pass-the-Hash** o crackeo → admin/SYSTEM local.

## Uso
1. `setup-vulnerable.ps1` — (Admin) **recrea** la mala config: concede a `BUILTIN\Users` lectura sobre
   las hives y crea una **shadow copy** que la captura. Crea `lowpriv` / `Lab12345!`.
2. `enumerate.ps1`        — (lowpriv) confirma la ACL y **prueba a abrir la SAM** en cada shadow copy
   por índice (`HarddiskVolumeShadowCopy1..20`).
3. `exploit.ps1`         — (lowpriv) copia `SAM`/`SYSTEM`/`SECURITY` de la shadow copy legible a `%TEMP%`
   y muestra el volcado **offline** (Impacket `secretsdump` / mimikatz) + Pass-the-Hash.
4. `cleanup.ps1`        — (Admin) quita la lectura de `Users`, borra la shadow copy del lab y los artefactos.

## Herramientas (las descarga el alumno, NO se empaquetan)
- **Impacket** `secretsdump.py ... LOCAL` — github.com/fortra/impacket
- **mimikatz** `lsadump::sam` — github.com/gentilkiwi/mimikatz
- PoC pública de referencia: **Invoke-HiveNightmare.ps1** / **HiveNightmare.exe** (GossiTheDog).

## Detección / defensa
- Parche de **julio 2021** (corrige la ACL). Comprobar: `icacls C:\Windows\System32\config\SAM` →
  `BUILTIN\Users` **no** debe tener `(R)`.
- **Borrar las shadow copies** existentes tras parchear (siguen conteniendo la ACL/hives vulnerables):
  `vssadmin delete shadows /all`.
- winPEAS / PrivescCheck detectan la ACL vulnerable de las hives.

> Nada probado fuera de Windows (entorno macOS): verificar en VM, en especial la lectura por
> `\\?\GLOBALROOT\...` desde .NET y la creación/borrado de la shadow copy.
