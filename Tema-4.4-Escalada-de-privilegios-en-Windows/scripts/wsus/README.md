# Laboratorio — WSUS spoofing (Tema 4.4)

Scripts del ejercicio «WSUS por HTTP contra WS01». Validados de principio a fin en el
laboratorio de la asignatura.

> ⚠️ **Entorno.** Laboratorio VirtualBox **aislado y autorizado**, con VMs propias.
> Material **docente**. No ejecutar nada de esto fuera de ese entorno.

## Topología (red interna `10.0.2.0/24`)

| Rol | Host | IP |
|---|---|---|
| Atacante | Kali | `10.0.2.101` (ajústala a la tuya con `ip -4 -br a`) |
| DC | DC01 | `10.0.2.5` (dominio `corp.local`) |
| Víctima | WS01 | `10.0.2.100` (Windows 10, usuario `CORP\empleado1`) |

Si das a Kali un 2.º adaptador para tener internet (p. ej. en puente), el nombre de la
interfaz del laboratorio puede cambiar: determínala con `ip -4 -br a` y usa la que tenga
la IP `10.0.2.x`.

## Orden de uso

**En Kali** (una sola vez):

```bash
./setup-pywsus-kali.sh        # clona pywsus, venv, requirements + lxml, PsExec64.exe, parche 404
```

**En Kali** (cada vez que montes el ataque):

```bash
sudo ./deploy-kali.sh         # ip_forward, iptables REDIRECT 8530, pywsus (bajo pty), tcpdump, arpspoof
```

**En WS01** (PowerShell **como administrador**):

```powershell
.\ws01-setup.ps1              # cliente WU -> WSUS del lab POR IP + limpia caché
.\ws01-run-attack.ps1         # fuerza escaneo (ServerSelection=1) + descarga + instala
.\ws01-verify.ps1             # ¿empleado1 en Administradores?
```

**Al terminar:**

```powershell
.\ws01-teardown.ps1 -RemoveWsusConfig   # en WS01
```
```bash
sudo ./teardown-kali.sh                 # en Kali
```

## Variables (sobrescribibles con entorno)

`IFACE` (eth0), `KALI_IP` (10.0.2.101), `DC_IP` (10.0.2.5), `WS_IP` (10.0.2.100),
`WSUS_PORT` (8530), `PYWSUS_DIR`, `PAYLOAD_EXE` (PsExec64.exe), `GROUP` (Administradores),
`TARGET_USER` (CORP\empleado1). Ejemplo: `sudo KALI_IP=10.0.2.50 IFACE=eth1 ./deploy-kali.sh`.

## Detalles que hacen que funcione (y que no son obvios)

- **pywsus necesita un pseudo-TTY.** Usa `termios`/`tty` sobre `stdin` y *peta* sin TTY;
  por eso `deploy-kali.sh` lo lanza con `script -qfc "…"`.
- **`lxml`** hace falta en el venv (`bs4(.., "xml")` lo usa) y `requirements.txt` no lo trae.
- **Parche del 404.** pywsus no contesta a los GET que no son del `.exe` (p. ej.
  `/selfupdate/...`) y el cliente lo da por caído; `setup-pywsus-kali.sh` le añade un 404.
- **`-H` de pywsus = IP de Kali**, no la del DC: es la URL desde la que WS01 baja el `.exe`.
- **Cliente por IP + `ServerSelection=1`.** Se configura `WUServer` a `http://10.0.2.5:8530`
  (por IP, no por nombre: el DNS da problemas durante el MITM) y el escaneo se fuerza con el
  API COM con `ServerSelection=1` (ssManagedServer), para que use el WSUS y no Windows
  Update de Microsoft (que en la red aislada no resuelve). Lo «elegante» en producción es la
  GPO del dominio; esto es el atajo de laboratorio.

## Si no te funciona

| Síntoma / HRESULT | Causa | Solución |
|---|---|---|
| «No se puede conectar al servicio de actualización» | No hay MITM activo / cliente en *backoff* | Montar la cadena + reiniciar servicios + borrar `SoftwareDistribution` |
| `0x8024402C` WU_E_PT_WINHTTP_NAME_NOT_RESOLVED | El escaneo iba a Windows Update de Microsoft | `WUServer` por IP + `ServerSelection=1` |
| `0x80240013` WU_E_DUPLICATE_ITEM | WS01 ya tenía el update (mismo UUID) cacheado | Reiniciar pywsus (UUID nuevo) + vaciar `SoftwareDistribution` |
| `Remove-Item: no acepta '/q'` | `rd /s /q` es sintaxis de `cmd`, no de PowerShell | En PS: `Remove-Item -Recurse -Force` |
| arpspoof/iptables piden contraseña | `sudo` sin TTY | `sudo` con contraseña por teclado, o `NOPASSWD` en el lab |
