# WSUS por HTTP: una actualización falsa como SYSTEM

**En la asignatura:** Tema 4.4, ejercicio «WSUS por HTTP contra WS01». Hazlo primero con las diapositivas; los
scripts siguen los mismos pasos (mismas letras).

## La idea
- Si los equipos buscan actualizaciones en un WSUS por **HTTP** (`http://...:8530`), quien se ponga en medio
  puede contestar como si fuera el WSUS.
- El cliente de Windows Update solo acepta binarios **firmados por Microsoft**, pero `PsExec64.exe` lo está y
  sus argumentos van en los metadatos: `pywsus` lo ofrece como actualización y el agente lo ejecuta **como
  SYSTEM**.
- No hace falta instalar WSUS: basta la GPO que apunta a él; el tráfico nunca le llega.

## Laboratorio
Instantánea `AD-44`: DC01, WS01 y Kali en la misma red. `pywsus` (GoSecure) y `PsExec64.exe` en Kali.

## Scripts
| Script | Dónde | Pasos | Qué hace |
|---|---|---|---|
| `setup-vulnerable.ps1` | DC01, administrador | A | GPO `AD44-WSUS` vinculada al dominio: WSUS en `http://dc01.corp.local:8530` |
| `run-attack.sh` | Kali | C, D, F | pywsus, `ip_forward`, `arpspoof`, `iptables` y deshacerlo al salir |
| `cleanup.ps1` | DC01, administrador | Revertir | `Remove-GPO AD44-WSUS` |

En WS01 (paso B y E, a mano): `gpupdate /force`; *Configuración > Windows Update > Buscar actualizaciones*;
`net localgroup Administradores`. Al acabar, como administrador:
`net localgroup Administradores CORP\empleado1 /del` y `gpupdate /force`.

```bash
./run-attack.sh <IP_WS01> <IP_KALI>
```

## Defensa
WSUS siempre por **HTTPS** (8531) con certificado de confianza; *Allow signed updates from an intranet
Microsoft update service location* solo si hace falta; detección de ARP spoofing en la red.
