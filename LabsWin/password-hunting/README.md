# Laboratorio — Password Hunting (credenciales en claro en el sistema)

PoC de escalada por **caza de credenciales** olvidadas en la máquina (MITRE
**T1552 — Unsecured Credentials**: .001 ficheros, .002 registro). VM de Windows
**aislada**. Solo educativo.

## Técnica
Admins y aplicaciones dejan contraseñas en claro en sitios predecibles. Un usuario sin
privilegios las **busca**, recupera las de una cuenta administradora y las **reutiliza** para
elevar. El `setup` planta la contraseña de `labadmin` en 5 ubicaciones clásicas:

| # | Ubicación | Qué se planta |
|---|---|---|
| 1 | `C:\Windows\Panther\Unattend.xml` | instalación desatendida con `<Password><Value>` |
| 2 | `C:\Users\Public\Transcripts\ConsoleHost_history.txt` | historial de PowerShell (`net use /user:`) |
| 3 | `C:\Apps\WebApp\web.config` | `Password=` en una cadena de conexión |
| 4 | `C:\Users\Public\passwords-old.txt` | fichero con `pass` en el **nombre** |
| 5 | `HKLM\SOFTWARE\LabApp` (valor `Password`) | credencial en el **registro** |

## Uso
1. `setup-vulnerable.ps1`  — (Admin) crea `labadmin` (admin) y `lowpriv`/`Lab12345!` y planta las creds.
2. `enumerate.ps1`         — (lowpriv) **caza** credenciales en las 5 ubicaciones.
3. `exploit.ps1`           — (lowpriv) recupera la password de `labadmin` del unattend.xml y la usa
   (tarea programada elevada) → crea `pwned`/`P@ssw0rd123!` en administradores.
4. `cleanup.ps1`           — (Admin) borra ficheros, registro, tarea y usuarios.

## Enumeración (¿hay credenciales?)
- `enumerate.ps1` (incluido) recorre unattend, historial PS, configs, nombres de fichero y registro.
- Automático: **winPEAS** (Searching passwords), **LaZagne**, **PrivescCheck**.
- Manual: `findstr /sim password *.xml *.ini *.txt` · `reg query HKLM /f password /t REG_SZ /s` ·
  `type $env:APPDATA\Microsoft\Windows\PowerShell\PSReadLine\ConsoleHost_history.txt`.

## Detección / defensa
- No guardar contraseñas en ficheros/scripts/registro; usar gestores de secretos / gMSA / LAPS.
- Borrar `unattend.xml`/`Panther` tras desplegar; limpiar historiales de consola.
- Mínimo privilegio y rotación de credenciales; auditar con winPEAS/LaZagne como el atacante.
