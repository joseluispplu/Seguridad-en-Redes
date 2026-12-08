# RemotePotato0: la autenticación del administrador desde otra sesión

**En la asignatura:** Tema 4.4, ejercicio «RemotePotato0 en WS01». Hazlo primero con las diapositivas; los
scripts siguen los mismos pasos (mismas letras).

## La idea
- Un usuario normal puede pedir a DCOM que active un objeto **en la sesión de otro usuario** conectado al
  mismo equipo. El objeto se autentica por NTLM como ese usuario.
- Módulo 2: se guarda como **hash NTLMv2** (`hashcat -m 5600`).
- Módulo 0: se reenvía (de RPC a HTTP) a `ntlmrelayx`, que la usa contra **LDAP** del DC y da a `empleado1`
  derechos de **DCSync**.

## Laboratorio
Instantánea `AD-44`: DC01 con la **firma LDAP en Ninguno**, WS01 con dos sesiones (el administrador del
dominio desconectado y `empleado1` en la consola) y Kali. `RemotePotato0.exe` (antonioCoco) en WS01.

## Scripts
| Script | Dónde | Pasos | Qué hace |
|---|---|---|---|
| `run-ws01.ps1` | WS01, `empleado1` | B, C, E | `query user`, el hash (módulo 2) y el relay (módulo 0) |
| `run-attack.sh` | Kali | D, F | `socat` 135 → WS01:9999, `ntlmrelayx --escalate-user` y DCSync de `krbtgt` |
| `cleanup.ps1` | DC01, administrador | Revertir | Quita a `empleado1` los derechos de replicación de la raíz del dominio |

```bash
./run-attack.sh <IP_WS01>
```
```powershell
.\run-ws01.ps1 -Kali <IP_KALI> -Sesion 1      # en WS01, como empleado1
.\cleanup.ps1                                  # en DC01
```

## Defensa
Parches desde octubre de 2022; firma LDAP y *channel binding*; administradores del dominio en *Protected Users*
y sin sesiones en puestos (tiering); alertas de cambios en la ACL de la raíz del dominio (5136) y de DCSync
(4662 con los GUID de replicación).
