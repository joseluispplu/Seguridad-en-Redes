# LLMNR / NBT-NS con Responder

**En la asignatura:** Tema 4.2, ejercicio «LLMNR / NBT-NS». Hazlo primero con las diapositivas; los scripts
siguen los mismos pasos (mismas letras) y enseñan cada comando antes de ejecutarlo.

## La idea
Cuando el DNS no resuelve un nombre (`\\servidorr`), Windows pregunta a toda la red por LLMNR y NBT-NS y se
fía de quien conteste. Responder contesta «soy yo» y la víctima le entrega su **NetNTLMv2**, que se rompe
offline (hashcat `-m 5600`) o se retransmite (ver [smb-relay](../smb-relay/)).

## Laboratorio
Kali y WS01 en la misma red; en WS01, sesión de `CORP\<tu_nombre>1`. LLMNR y NBT-NS vienen **activados** por
defecto: no hay que preparar nada.

## Scripts
| Script | Dónde | Pasos | Qué hace |
|---|---|---|---|
| `enumerate.ps1` | WS01 | — / H | Dice si LLMNR y NBT-NS están activos (antes del ataque y después de la defensa) |
| `exploit.sh` | Kali | A, C, D, E | Responder en escucha, romper el hash con rockyou y comprobar la credencial |
| `defensa.ps1` | DC01, administrador | F, G | GPO que desactiva LLMNR en la OU de las estaciones y opción del DHCP que desactiva NetBIOS |
| `cleanup.ps1` | DC01, administrador | Revertir | Borra la GPO y la opción del DHCP (o vuelve a la instantánea `AD-base`) |

```bash
./exploit.sh eth0          # paso B: en WS01, \\servidorr en el Explorador
```
```powershell
.\defensa.ps1 -OU 'OU=Estaciones,DC=corp,DC=local'   # el DN de TU OU de estaciones
```
