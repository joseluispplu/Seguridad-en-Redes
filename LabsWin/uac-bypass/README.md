# Laboratorio — Bypass de UAC (Medium IL → High IL)

PoC de **bypass de UAC** abusando de binarios **auto-elevables** (MITRE **T1548.002 —
Bypass User Account Control**). VM de Windows **aislada**. Solo educativo.

## Concepto (importante)
UAC **no es una frontera de seguridad**. Si la cuenta **ya pertenece a Administradores**, su
proceso normal corre con un **token filtrado (Medium Integrity)**. Ciertos binarios firmados de
Windows tienen `autoElevate=true` y se elevan **sin prompt**; si además leen una clave en **HKCU**
(escribible por el usuario), el atacante la **secuestra** para que el binario ejecute su comando ya
en **High Integrity**.

> Por eso `setup-vulnerable.ps1` **no instala** nada vulnerable: solo crea una cuenta admin y deja
> UAC en su **nivel por defecto** (lo explotable). El bypass **NO funciona** para un usuario
> estándar (`lowpriv`) ni con UAC en "Notificar siempre".

## Técnicas incluidas (`exploit.ps1 -Technique ...`)

**Familia A — secuestro de clases en HKCU** (un binario auto-elevable lee una clave de Registro escribible por el usuario):
| Técnica | Binario | Clave HKCU secuestrada |
|---|---|---|
| `fodhelper` (def.) | `fodhelper.exe` | `...\Classes\ms-settings\Shell\Open\command` (+ `DelegateExecute`) |
| `computerdefaults` | `computerdefaults.exe` | `...\Classes\ms-settings\Shell\Open\command` (+ `DelegateExecute`) |
| `eventvwr` | `eventvwr.exe` | `...\Classes\mscfile\shell\open\command` (clásico; parcheado en Win10 ≥ 1703) |

**Familia B — variable de entorno + tarea programada** (mecanismo DISTINTO, no toca COM/Classes):
| Técnica | Primitivo | Cómo |
|---|---|---|
| `silentcleanup` | `HKCU\Environment\windir` + tarea `\Microsoft\Windows\DiskCleanup\SilentCleanup` | La tarea corre con **máxima prioridad (elevada)** aunque la dispare un usuario normal, y su acción es `%windir%\system32\cleanmgr.exe …`. Secuestrando la variable de usuario **`windir`**, el "ejecutable" pasa a ser tu comando; el sufijo se anula con `& REM `. Se restaura `windir` al terminar. |

> **Por qué la Familia B:** demuestra que el bypass de UAC no es solo "el truco de `fodhelper`". Aquí el primitivo abusado es una **variable de entorno de usuario** + una **tarea auto-elevable** (MITRE T1548.002 + T1574.007), no una clave de clases. La superficie es amplia: **UACMe** documenta 70+ métodos.

## Uso
1. `setup-vulnerable.ps1`  — (Admin) crea `labadmin` (admin) y `lowpriv`/`Lab12345!`; UAC por defecto.
2. **Inicia sesión como `labadmin`** (proceso Medium IL).
3. `enumerate.ps1`         — comprueba las 3 condiciones (UAC, admin, Medium IL).
4. `exploit.ps1`           — secuestra HKCU, lanza el binario auto-elevable → comando en High IL;
   deja prueba en `C:\Windows\Temp\uac_proof.txt` y crea `pwned`/`P@ssw0rd123!` en administradores.
   - Prueba también la otra familia: `exploit.ps1 -Technique silentcleanup`.
5. `cleanup.ps1`           — (Admin) borra claves HKCU, restaura la variable `windir`, restaura UAC y borra los usuarios.

## Detección / defensa
- **UAC al máximo** ("Notificar siempre", `ConsentPromptBehaviorAdmin=2`) bloquea estos bypass.
- No usar cuentas de admin para el día a día (cuenta separada y de usuario estándar).
- Monitorizar escrituras en `HKCU\Software\Classes\...\shell\open\command` y la ejecución de
  `fodhelper/computerdefaults/eventvwr` lanzando `cmd/powershell` (Sysmon).
- Para `silentcleanup`: vigilar escrituras en **`HKCU\Environment\windir`** (una variable de entorno
  de usuario no debería redefinir `windir`) y que **`SilentCleanup`** lance un proceso distinto de
  `cleanmgr.exe` (Sysmon Event ID 1, árbol de procesos de `svchost`/`taskeng`).
- Herramienta de referencia ofensiva: **UACMe** (hfiref0x), 70+ métodos.
