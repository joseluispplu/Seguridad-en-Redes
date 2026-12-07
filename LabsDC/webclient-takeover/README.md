# WebClient: de la coerción por HTTP a administrador de WS01

**En la asignatura:** Tema 4.3, ejercicio «WebClient: de la coerción a administrador de WS01». Hazlo primero
con las diapositivas; los scripts siguen los mismos pasos (mismas letras) y enseñan cada comando antes de
ejecutarlo.

## La idea
- Una autenticación que llega por **SMB** no se puede retransmitir a LDAP: pide firma.
- El servicio **WebClient** (el cliente WebDAV de Windows) hace que la estación abra rutas `\\kali@80\x`
  **por HTTP**, y esa autenticación sí se retransmite a LDAP.
- Se fuerza a WS01 a abrir esa ruta (PrinterBug). Llega `WS01$` por HTTP y `ntlmrelayx` la lleva a LDAPS del
  DC con `--delegate-access`: crea un equipo y le da RBCD sobre WS01. Con S4U, un ticket «como Administrador»
  para WS01.
- Dos condiciones:
  - WebClient **arrancado** en WS01. En Windows 10/11 viene en manual y arranca al abrir una ruta WebDAV.
  - Kali con un **nombre sin punto**: WebDAV solo manda credenciales a la zona Intranet. Cualquier usuario del
    dominio puede crear el registro `kali` → `<IP_KALI>` en el DNS de AD (ADIDNS).

## Laboratorio
Instantánea `AD-LDAP` (la CA le da al DC el certificado de LDAPS), WS01 y Kali, con un usuario cualquiera
(`<tu_nombre>1`). `dnstool.py` y `printerbug.py` son de [krbrelayx](https://github.com/dirkjanm/krbrelayx):
el script lo busca en `~/krbrelayx` (o en `$KRBRELAYX`).

## Scripts
| Script | Dónde | Pasos | Qué hace |
|---|---|---|---|
| `setup-vulnerable.ps1` | WS01, administrador | A | Arranca WebClient (atajo de laboratorio) |
| `run-attack.sh` | Kali | B a F | Comprueba WebClient, crea `kali` en el DNS, `ntlmrelayx` a LDAPS, PrinterBug por HTTP, S4U y `secretsdump` |
| `cleanup.ps1` | DC01, administrador | Revertir | Quita la RBCD de WS01, borra el equipo creado y el registro `kali` |

```bash
./run-attack.sh <tu_nombre>1 '<pass>' <IP_WS01> <IP_KALI>
```
```powershell
.\cleanup.ps1 -Equipo <EQUIPO_CREADO>      # el nombre que dio ntlmrelayx, sin $
```
Al acabar, en WS01: `Stop-Service WebClient`.

## Defensa
Firma LDAP y *channel binding* (el relay falla); `MachineAccountQuota = 0`; WebClient deshabilitado y Spooler
parado donde no hagan falta; vigilar la creación de equipos (4741) y los cambios de
`msDS-AllowedToActOnBehalfOfOtherIdentity` (5136).
