# Laboratorio — Credential Dumping vía SSP (mimilib / memssp)

PoC educativa en un host/DC de laboratorio **aislado**. Un atacante con privilegios de
administrador registra un **Security Support Provider (SSP) malicioso** en LSA; a partir de
ahí, **cada inicio de sesión** deja la contraseña **en texto claro**.

MITRE: **T1547.005** (Security Support Provider) + **T1003** (OS Credential Dumping).

## Idea
Un **SSP** es una DLL que **LSA** carga al arranque para gestionar la autenticación. Un SSP
malicioso (**mimilib**) registrado en LSA intercepta y guarda las credenciales en claro de
cada logon. Es a la vez **captura de credenciales** y **persistencia**. Requiere ser ya
administrador local (no es una escalada por sí misma), por eso este lab no tiene
`setup-vulnerable` — la "condición" es tener admin en el host.

## Dos variantes
- **En memoria (`exploit-memory.ps1`)** — `mimikatz misc::memssp`. No toca disco, **no persiste**
  (se pierde al reiniciar). Captura en `C:\Windows\System32\mimilsa.log`.
- **En disco (`exploit-disk.ps1`)** — copia `mimilib.dll` a System32 y la añade a
  *Security Packages* de LSA. **Persiste** tras reinicio. Captura en `kiwissp.log`.

## Ficheros
- `exploit-memory.ps1` — guía de la variante volátil (mimikatz memssp).
- `exploit-disk.ps1`   — (Admin) instala el SSP persistente (necesita `mimilib.dll`).
- `cleanup.ps1`        — (Admin) retira `mimilib` de LSA y borra DLL/logs.
- (sin `setup-vulnerable`: la técnica requiere ser ya admin en el host).

## Flujo (variante persistente)
1. (Admin host)  `.\exploit-disk.ps1`  → **reiniciar**
2. Forzar/esperar un login →  `type C:\Windows\System32\kiwissp.log`
3. (Admin host)  `.\cleanup.ps1`

## Detección / defensa
- **LSA Protection (RunAsPPL)** y **Credential Guard** dificultan la carga de SSP no firmados.
- Vigilar cambios en `HKLM\SYSTEM\CurrentControlSet\Control\Lsa\Security Packages`
  (Sysmon Event ID 13) y la aparición de `kiwissp.log`/`mimilsa.log`.
- Alertar sobre **Event ID 4611/4614/4622** (registro de paquetes de seguridad en LSA).
