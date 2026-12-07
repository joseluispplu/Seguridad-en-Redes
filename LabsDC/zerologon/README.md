# Zerologon (CVE-2020-1472): solo comprobar

**En la asignatura:** referencia histórica del Tema 4.3. **El DC del laboratorio no es vulnerable**: Windows
Server 2022 sale con la corrección de Netlogon (agosto de 2020, obligatoria desde febrero de 2021). Este
laboratorio solo **comprueba**; no trae el exploit.

## La idea
Netlogon cifraba con AES-CFB8 y un vector de inicialización de ceros. Con una credencial de ceros, más o menos
1 de cada 256 intentos se aceptaba: sin contraseña, el atacante se autenticaba como la cuenta de equipo del DC
y le ponía la contraseña **vacía**. Después, DCSync sin credenciales. El ataque **rompe el DC** (su contraseña
en AD deja de coincidir con la local) si no se restaura.

## Script
| Script | Dónde | Qué hace |
|---|---|---|
| `enumerate.sh` | Kali | Prueba no destructiva con NetExec: debe decir que DC01 **no** es vulnerable |

```bash
./enumerate.sh
```

## Si quieres verlo funcionar
Necesitas un DC **sin la corrección** (Windows Server 2016/2019 instalado desde una ISO anterior a agosto de
2020, sin actualizar), en una red aislada y con instantánea. Exploit y restauración:
[SecuraBV/CVE-2020-1472](https://github.com/SecuraBV/CVE-2020-1472) y
[dirkjanm/CVE-2020-1472](https://github.com/dirkjanm/CVE-2020-1472) (`reinstall_original_pw.py`).

## Defensa
La actualización de agosto de 2020 y el modo de aplicación obligatoria. Eventos 5827/5829 (conexiones
Netlogon vulnerables) y 4742 (cambio de la cuenta de equipo del DC).
