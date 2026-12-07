# Kerberoasting

**En la asignatura:** Tema 4.3, ejercicio «Kerberoasting». Hazlo primero con las diapositivas; los scripts siguen los mismos pasos (mismas letras) y enseñan cada comando antes de ejecutarlo.

## La idea
Cualquier usuario del dominio puede pedir un ticket de servicio (TGS) para cualquier SPN. El ticket va cifrado
con la clave de la cuenta del servicio: si es una cuenta de **usuario** con contraseña débil, se rompe offline
(hashcat `-m 13100`). Variante **dirigida**: con `GenericWrite` sobre otro usuario, le pones un SPN, pides su
ticket y lo quitas.

## Laboratorio
Instantánea `AD-WEB`: `svc_sql` (`MSSQLSvc/ws02.corp.local:1433`) y `svc_web` (`HTTP/intranet.corp.local`) ya
existen desde el Tema 4.2, con una contraseña de rockyou. **No se crea ninguna cuenta.** Para la dirigida, un
permiso `GenericWrite` de `<tu_nombre>1` sobre `empleado1`.

## Scripts
| Script | Dónde | Pasos | Qué hace |
|---|---|---|---|
| `enumerate.ps1` | DC01 | B | Cuentas de usuario con SPN, sin las de equipo |
| `exploit.sh` | Kali | A, C, D | Lista los SPN, pide los tickets y los rompe |
| `setup-dirigido.ps1` | DC01, administrador | E | Da `GenericWrite` a `<tu_nombre>1` sobre `empleado1` (el error de configuración) |
| `exploit-dirigido.sh` | Kali | F | `bloodyAD` pone un SPN a `empleado1`, `GetUserSPNs` pide su ticket y `bloodyAD` lo quita |
| `cleanup.ps1` | DC01, administrador | Revertir | Quita el permiso |

```bash
./exploit.sh <tu_nombre>1 '<pass>'
./exploit-dirigido.sh <tu_nombre>1 '<pass>'
```
```powershell
.\setup-dirigido.ps1 -Usuario1 <tu_nombre>1
.\cleanup.ps1 -Usuario1 <tu_nombre>1
```
Si `empleado1` no está en `CN=Users`, ajusta el DN en los dos `.ps1`.
