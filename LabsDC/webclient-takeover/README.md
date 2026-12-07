# WebClient: de la coerción por HTTP a administrador de la estación

**En la asignatura:** Tema 4.3, tabla «Relay: de dónde viene y a dónde va»: para retransmitir a **LDAP** hace
falta que la autenticación llegue por **HTTP**. No tiene ejercicio guiado: este laboratorio lo es. Junta la
[coerción](../petitpotam-coercion/) del ejercicio ESC8 y la RBCD de [mitm6](../mitm6-ipv6/).

## La idea
- Una autenticación que llega por **SMB** no se puede retransmitir a LDAP: pide firma.
- El servicio **WebClient** (el cliente WebDAV de Windows) hace que la estación acceda a rutas
  `\\nombre@80\x` **por HTTP**, y esa autenticación sí se retransmite a LDAP.
- Se fuerza a WS01 a acceder a `\\kali@80\x` (coerción, como en ESC8). Llega `WS01$` por HTTP y `ntlmrelayx`
  la lleva a LDAPS del DC con `--delegate-access`: crea un equipo y le da RBCD sobre WS01. Con S4U, un ticket
  «como Administrador» para WS01.
- Dos condiciones:
  - WebClient tiene que estar **arrancado** en WS01. En Windows 10/11 viene instalado, en manual, y arranca
    al abrir una ruta WebDAV.
  - Kali tiene que tener un **nombre sin punto**: Windows solo manda las credenciales por WebDAV a la zona
    Intranet. Cualquier usuario del dominio puede crear un registro en el DNS de AD (ADIDNS): `kali` →
    `<IP_KALI>`.

## Laboratorio
DC01, WS01 y Kali, con un usuario cualquiera (`<tu_nombre>1`). Instantánea de WS01 y del DC antes.

## Scripts
| Script | Dónde | Pasos | Qué hace |
|---|---|---|---|
| `setup-vulnerable.ps1` | WS01, administrador | A | Arranca WebClient (atajo de laboratorio: en una empresa lo arranca el usuario al abrir un recurso WebDAV) |
| `run-attack.sh` | Kali | B a G | Comprueba WebClient, crea `kali` en el DNS, `ntlmrelayx` a LDAPS, coerción por HTTP, S4U y `secretsdump` |
| `cleanup.ps1` | DC01, administrador | Revertir | Quita la RBCD de WS01, borra el equipo creado y el registro `kali` |

```bash
./run-attack.sh <tu_nombre>1 '<pass>' <IP_WS01> <IP_KALI>
```
`dnstool.py` es de [krbrelayx](https://github.com/dirkjanm/krbrelayx) y `PetitPotam.py`, de
[PetitPotam](https://github.com/topotam/PetitPotam): clónalos en Kali. Qué método de coerción responde por
HTTP depende de la versión de WS01: el script prueba PetitPotam y, si no, Coercer.

## Defensa
Firma LDAP y *channel binding* (el relay falla); WebClient deshabilitado donde no haga falta;
`MachineAccountQuota = 0`; vigilar la creación de equipos y los cambios de
`msDS-AllowedToActOnBehalfOfOtherIdentity` (5136).
