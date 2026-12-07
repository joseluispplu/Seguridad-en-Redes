# Password spraying y fuerza bruta

**En la asignatura:** Tema 4.3, ejercicio «Password spraying y fuerza bruta». Hazlo primero con las diapositivas; los scripts siguen los mismos pasos (mismas letras) y enseñan cada comando antes de ejecutarlo.

## La idea
**Spraying**: una contraseña típica contra muchas cuentas, un intento por cuenta: no salta el bloqueo.
**Fuerza bruta**: muchas contraseñas contra una cuenta: con una política de bloqueo, la bloquea. Kerbrute
pregunta al KDC (eventos 4768/4771, **no 4625**); NetExec, por SMB/NTLM (4776).

## Laboratorio
DC01 y Kali. Los usuarios que ya tienes (`empleado1` / `Passw0rd1`, `empleado2`...) y `validos.txt`, la lista
del ejercicio de Kerbrute del Tema 4.2. No se crea ningún usuario.

## Scripts
| Script | Dónde | Pasos | Qué hace |
|---|---|---|---|
| `setup-vulnerable.ps1` | DC01, administrador | B | Bloqueo tras 5 fallos en 10 min y auditoría de Kerberos y de validación de credenciales |
| `exploit.sh` | Kali | A, C, D, E, F | Lee la política, spraying con Kerbrute, fuerza bruta contra `empleado2`, spraying por SMB |
| `eventos.ps1` | DC01, administrador | E, G | Estado de `empleado2` (bloqueada, fallos) y los eventos 4768/4771/4776/4740 |
| `cleanup.ps1` | DC01, administrador | Revertir | Desbloquea a `empleado2` y quita el umbral de bloqueo |

```bash
./exploit.sh <tu_nombre>1 '<pass>'
```
Los nombres de las subcategorías de `auditpol` dependen del idioma del DC: el script ejecuta antes
`auditpol /list /subcategory:*`. Si los de la ISO en español no coinciden (una tilde, un plural), edítalos.
