# Laboratorio — Token Impersonation (familia Potato)

PoC de escalada por **abuso de `SeImpersonatePrivilege`** (MITRE **T1134.001/.002 — Access
Token Manipulation**). VM de Windows **aislada**. Solo educativo.

> **Importante (matiz):** `SeImpersonate` NO es una misconfiguración: lo tienen **por defecto**
> las cuentas de servicio (IIS/AppPool, MSSQL, `LOCAL SERVICE`, `NETWORK SERVICE`). No se "instala"
> la vulnerabilidad: se **simula el punto de partida** (caer como cuenta de servicio) y luego se
> abusa del privilegio con una **herramienta externa** que el alumno descarga (no se empaqueta).

## Herramientas (las descarga el alumno)
| Tool | Cuándo | Descarga |
|---|---|---|
| **PrintSpoofer** | Spooler activo (Win10/Win11/Server con Print Spooler) | github.com/itm4n/PrintSpoofer |
| **GodPotato** | Sin Spooler (vía RPC/DCOM); .NET 3.5–4.x | github.com/BeichenDream/GodPotato |
| JuicyPotato | Equipos antiguos (< Win10 1809 / < Server 2019) | github.com/ohpe/juicy-potato |

Regla práctica: prueba primero **PrintSpoofer**; si el Spooler está deshabilitado, **GodPotato**.

## Las 3 PoC
- **`poc1-service-account/`** — *realista*: un servicio corre como **NETWORK SERVICE** y ejecuta un
  **script de datos escribible**. El alumno **inyecta** una reverse shell → recibe shell como
  NETWORK SERVICE (trae SeImpersonate) → Potato → SYSTEM. Imita un RCE de IIS/MSSQL.
- **`poc2-grant/`** — *simulado*: el setup **concede** `SeImpersonatePrivilege` a `lowpriv` (secedit)
  → el alumno va directo al abuso del token. Más simple.
- **`poc3-printspoofer/`** — PoC **dedicada a PrintSpoofer** (requisito del Spooler, uso, payload).

Cada PoC: `setup-*` (variantes **win10** y **win11**) · `enumerate.ps1` (`whoami /priv`) ·
`exploit.ps1` · `cleanup.ps1`.

## Win10 vs Win11 (diferencia real del lab)
- **win10**: el setup deja el **Spooler activo** → funciona **PrintSpoofer**.
- **win11**: el setup **deshabilita el Spooler** (hardening post-PrintNightmare) → PrintSpoofer falla,
  usa **GodPotato** (no necesita Spooler).
  > No es una ley del SO: es una elección didáctica para que se vea cuándo cae cada Potato.

## Flujo y comprobación
1. Caer como cuenta de servicio (PoC1) o tener SeImpersonate (PoC2).
2. `whoami /priv` → debe aparecer **SeImpersonatePrivilege** (y a menudo SeAssignPrimaryTokenPrivilege).
3. `PrintSpoofer.exe -i -c cmd`  /  `GodPotato.exe -cmd "cmd /c whoami"` → contexto **SYSTEM**.
4. Prueba: crea `pwned`/`P@ssw0rd123!` en administradores y/o `whoami` = `nt authority\system`.

## Nota: `secedit` (lo usan PoC2 y PoC3)
`secedit` es la herramienta CLI de Windows para gestionar la **directiva de seguridad local**
(lo mismo que `secpol.msc`, pero por script). La uso porque **no hay cmdlet nativo de PowerShell**
para conceder un *user right* como `SeImpersonatePrivilege`. Flujo en los `setup-*`:
```
secedit /export   /cfg secpol.cfg /areas USER_RIGHTS   # 1. volcar política actual
#   2. editar secpol.cfg: añadir el SID de lowpriv a la línea SeImpersonatePrivilege = ...
secedit /import   /db secpol.sdb /cfg secpol.cfg /areas USER_RIGHTS   # 3. cargar en BBDD temporal
secedit /configure /db secpol.sdb /areas USER_RIGHTS                  # 4. APLICAR
gpupdate /target:computer /force                                     # 5. refrescar
```
Detalles que importan:
- Los derechos van bajo `[Privilege Rights]`; las cuentas se listan por **SID con `*` delante**
  (`SeImpersonatePrivilege = *S-1-5-6,*S-1-5-32-544,*S-1-5-21-...`).
- El `.cfg` debe ir en **Unicode (UTF-16)** → en los scripts: `-Encoding Unicode`. En ASCII/UTF-8 falla.
- El cambio de un *user right* **se aplica al iniciar sesión**, y SeImpersonate es de los privilegios que
  **UAC filtra** en un inicio de sesión interactivo: para verlo en `whoami /priv`, `lowpriv` debe entrar
  **por WinRM** (`evil-winrm` o `Enter-PSSession localhost`). El setup lo añade a *Usuarios de
  administración remota* y activa WinRM.
- `cleanup.ps1` hace lo inverso: exporta, **quita** el SID de esas líneas y vuelve a aplicar (revoca).

## Defensa
- Mínimo privilegio en cuentas de servicio; **virtual/gMSA accounts**; evitar SeImpersonate donde no haga falta.
- Parchear y endurecer servicios expuestos (IIS/MSSQL); deshabilitar Spooler si no se usa.
- Detección: procesos hijos anómalos de cuentas de servicio, named pipes sospechosos (Sysmon).
