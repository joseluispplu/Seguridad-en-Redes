# SMB Relay

**En la asignatura:** Tema 4.3, ejercicio «SMB Relay». Hazlo primero con las diapositivas; los scripts siguen
los mismos pasos (mismas letras) y enseñan cada comando antes de ejecutarlo.

## La idea
NTLM no ata la autenticación al servidor de destino. Si la víctima se autentica contra Kali (por ejemplo,
porque Responder envenena `\\servidorr`), `ntlmrelayx` reenvía esa autenticación **en vivo** a otro equipo que
no exige firma SMB. Si el usuario es administrador de ese equipo, se vuelca la SAM o se ejecutan comandos.

## Laboratorio
Kali, WS01 (la víctima, sesión de `CORP\empleado1`) y WS02 (el objetivo). Las estaciones **no exigen firma
SMB** por defecto (DC01 sí): no hay que tocarla. Lo que se prepara es que `empleado1` sea administrador de WS02.

## Scripts
| Script | Dónde | Pasos | Qué hace |
|---|---|---|---|
| `setup-vulnerable.ps1` | WS02, administrador | A | Mete `CORP\empleado1` en `Administradores` |
| `exploit.sh` | Kali | B, C, D, F, G | Lista de objetivos sin firma, Responder sin SMB/HTTP, `ntlmrelayx` (SAM, comando, SOCKS) |
| `cleanup.ps1` | WS02, administrador | Revertir | Saca a `empleado1` de `Administradores` |
| `restaurar-responder.sh` | Kali | Revertir | Vuelve a poner `SMB = On` y `HTTP = On` en `Responder.conf` |

El paso E lo haces tú en WS01: `\\servidorr` en el Explorador.
