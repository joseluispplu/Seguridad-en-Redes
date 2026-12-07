# Laboratorio — Pass-the-Certificate (PtC)

PoC educativa en un dominio de laboratorio **aislado**. Autenticarse en AD con un
**certificado + clave privada** por **Schannel/LDAPS** (cuando **PKINIT** no está disponible)
y, desde ahí, escalar por LDAP.

MITRE: **T1550** (Use Alternate Authentication Material) — variante certificado.

## Idea
Tras obtener un certificado de una cuenta (por una vía de **AD CS**: ESC1, ESC8…), lo normal
es autenticarse con **PKINIT** (`certipy auth`). Si el KDC no soporta PKINIT pero el LDAP
acepta **Schannel** (LDAPS con autenticación por certificado), **passthecert** (AlmondOffSec)
te da una **ldap-shell** con la identidad del certificado, desde la que **modificar el
directorio**: concederte **DCSync**, montar **RBCD**, resetear contraseñas, crear equipos.

> **Topología:** Kali + **DC** con LDAPS. Necesita un `.pfx` previo — sácalo de
> `LabsDC/adcs-esc1/` o `LabsDC/adcs-esc8/`. Herramientas: **certipy-ad**, **passthecert.py**.
> Sin `setup` propio: la "condición" es tener el certificado.

## Ficheros
- `exploit.sh` — (Kali) separa cert/clave del `.pfx` y abre `passthecert.py -action ldap-shell`,
  con ejemplos de escalada (`modify_user -elevate`, `set_rbcd`, `add_computer`, `change_password`).

## Flujo
1. Obtén un `.pfx` (p. ej. `LabsDC/adcs-esc1/`).
2. (Kali)  `./exploit.sh <DC_IP> lab.local user.pfx`
3. En la ldap-shell → `modify_user <victima> -elevate` → `secretsdump -just-dc` (DCSync).

## Detección / defensa
- Proteger la **CA y las plantillas** (evitar ESC1/ESC8), exigir **EPA** en LDAPS.
- Vigilar autenticaciones por **certificado (Schannel)** anómalas y cambios en el directorio
  (WriteDacl/DCSync) tras un bind por certificado.
