# mitm6: IPv6 DNS takeover y relay a LDAPS

**En la asignatura:** Tema 4.3, diapositiva «IPv6 DNS Takeover (mitm6)». No tiene ejercicio guiado: este
laboratorio lo es. Léelo entero antes de lanzar nada: **mitm6 corta el DNS de las víctimas** mientras corre.

## La idea
Windows prefiere IPv6 y pide DHCPv6 aunque la red sea IPv4. `mitm6` contesta a esas peticiones y se pone como
**servidor DNS IPv6** de las víctimas. Cuando preguntan por `wpad`, les dice que es Kali; `ntlmrelayx` les sirve
un WPAD, pide autenticación por **HTTP** y la retransmite a **LDAPS** del DC. Con la cuenta de un equipo,
`--delegate-access` crea un equipo nuevo (MachineAccountQuota = 10) y le da delegación sobre la víctima (RBCD):
con S4U, un ticket «como Administrador» para la víctima.

LDAPS funciona porque la CA del Tema 4.2 le dio un certificado al DC.

## Laboratorio
DC01, WS01 (la víctima) y Kali. Instantánea de WS01 y del DC antes de empezar.

## Scripts
| Script | Dónde | Pasos | Qué hace |
|---|---|---|---|
| `run-attack.sh` | Kali | 1 a 5 | `ntlmrelayx` a LDAPS, `mitm6`, provocar la autenticación, S4U y `secretsdump` |
| `cleanup.ps1` | DC01, administrador | Revertir | Quita la RBCD de WS01 y borra el equipo creado |

```bash
./run-attack.sh ws01 [interfaz]
```
```powershell
.\cleanup.ps1 -Victima WS01 -Equipo <EQUIPO_CREADO>      # el nombre que dio ntlmrelayx, sin $
```

## Si no llega nada
La víctima tiene que pedir DHCPv6: `ipconfig /renew6` en WS01, o reiniciarla. Después, abrir Edge (el WPAD se
pide al detectar el proxy). Al parar `mitm6`, WS01 recupera el DNS cuando caduca la concesión (unos minutos)
o con `ipconfig /release6`.

## Defensa
Desactivar IPv6 si no se usa o RA-Guard / DHCPv6-Guard en los conmutadores; firma LDAP y *channel binding*;
`MachineAccountQuota = 0`; un registro `wpad` en el DNS (o desactivar la detección automática de proxy).
