# AS-REP Roasting

**En la asignatura:** Tema 4.3, ejercicio «AS-REP Roasting». Hazlo primero con las diapositivas; los scripts siguen los mismos pasos (mismas letras) y enseñan cada comando antes de ejecutarlo.

## La idea
Si una cuenta tiene `DONT_REQ_PREAUTH` («No pedir la autenticación previa de Kerberos»), el KDC entrega a
**cualquiera**, sin credenciales, un AS-REP con una parte cifrada con la clave del usuario. Se rompe offline
(hashcat `-m 18200`).

## Laboratorio
DC01 y Kali. La cuenta es `empleado2`: en la instantánea `AD-LDAP` ya tiene la opción (Tema 4.2); si partes de
`AD-base`, la activa `setup-vulnerable.ps1`. No se crea ningún usuario.

## Scripts
| Script | Dónde | Pasos | Qué hace |
|---|---|---|---|
| `setup-vulnerable.ps1` | DC01, administrador | A | Lista las cuentas con la opción y, si falta, se la pone a `empleado2` |
| `exploit.sh` | Kali | B, C, D | Sin credenciales con `validos.txt`; con un usuario, sin lista; hashcat y john |
| `eventos.ps1` | DC01, administrador | E | Los 4768 de `empleado2` (tipo de preautenticación 0) |
| `cleanup.ps1` | DC01, administrador | Revertir | Vuelve a exigir la preautenticación a `empleado2` |

```bash
./exploit.sh <tu_nombre>1 '<pass>'
```
Si la contraseña de `empleado2` no está en rockyou, añádela a un diccionario propio.
