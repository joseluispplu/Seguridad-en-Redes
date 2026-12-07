# Laboratorio — Evil-WinRM (WinRM / movimiento lateral)

PoC educativa en un host de laboratorio **aislado**. Obtener una **shell de PowerShell** por
**WinRM** con Evil-WinRM, y usar sus funciones (PtH, ejecución en memoria, transferencia).

MITRE: **T1021.006** (Remote Services: Windows Remote Management).

## Idea
**WinRM** (PSRP) permite administrar Windows en remoto por HTTP **5985** / HTTPS **5986**.
Si tienes credenciales (o el hash NT) de un usuario **admin** o miembro de **Remote
Management Users**, **Evil-WinRM** (Hackplayers, en Kali) te da una shell PowerShell completa
con funciones muy cómodas para el pentest: Pass-the-Hash, cargar scripts/ejecutar `.exe` en
memoria, enumerar servicios y subir/descargar ficheros.

## Ficheros
- `setup-vulnerable.ps1` — (Admin, objetivo) habilita WinRM y mete a `winrmuser` (bajo
  privilegio) en **Remote Management Users** para que pueda conectarse.
- `enumerate.ps1`        — (objetivo/Kali) comprueba WinRM (`Test-WSMan`, puertos, grupo).
- `exploit.sh`           — (Kali) `evil-winrm` con password / **PtH** y las funciones del menú.
- `cleanup.ps1`          — (Admin) saca al usuario del grupo y lo elimina.

## Flujo
1. (Admin objetivo)  `.\setup-vulnerable.ps1`
2. (Kali)            `nxc winrm <IP> -u winrmuser -p Lab12345!`  (o `.\enumerate.ps1` en el host)
3. (Kali)            `./exploit.sh <IP> winrmuser Lab12345!`
4. (Admin objetivo)  `.\cleanup.ps1`

## Funciones clave de Evil-WinRM
- `-p` contraseña · `-H` **Pass-the-Hash** · `-c/-k -S` login con **certificado** · `-S` SSL.
- `-s <dir>` cargar scripts PS en memoria · `-e <dir>` + `Invoke-Binary` ejecutar `.exe`.
- `services`, `upload`, `download`, `-l` (logs).

## Detección / defensa
- Limitar quién está en **Remote Management Users**; WinRM sobre **HTTPS**; restringir
  5985/5986 por firewall a hosts de gestión.
- Vigilar **Event ID 4624 (tipo 3)** y el canal `Microsoft-Windows-WinRM`, y ejecuciones de
  PowerShell anómalas (Script Block Logging 4104).
