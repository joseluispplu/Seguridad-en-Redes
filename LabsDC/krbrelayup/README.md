# KrbRelayUp: de usuario del dominio a SYSTEM en su propio equipo

**En la asignatura:** Tema 4.4, ejercicio «KrbRelayUp en WS01». Hazlo primero con las diapositivas; los scripts
siguen los mismos pasos (mismas letras) y enseñan cada comando antes de ejecutarlo.

## La idea
- Desde la sesión de `empleado1` en WS01, sin privilegios locales, se fuerza a **SYSTEM de WS01** a
  autenticarse por Kerberos y se **reenvía a LDAP** del DC (sin firma LDAP obligatoria).
- Con esa sesión LDAP como `WS01$`: o se configura **RBCD** de WS01 hacia un equipo que creamos (cuota de
  equipos), o se escribe una **Shadow Credential** en `WS01$`.
- Con S4U, un ticket «como Administrador» para WS01 y un servicio `KrbSCM`: **SYSTEM**.

## Laboratorio
Instantánea `AD-44`: DC01, WS01 y Kali. `KrbRelayUp.exe` (SharpCollection) servido desde Kali
(`python3 -m http.server 80` en `~/lab-44`).

## Scripts
| Script | Dónde | Pasos | Qué hace |
|---|---|---|---|
| `enumerate.sh` | Kali | A | Cuota de equipos (`maq`) y firma LDAP (`ldap-checker`) |
| `run-attack.ps1` | WS01, `empleado1` (consola) | C, D, E (J con `-ShadowCred`) | Descarga, relay y `spawn` |
| `defensa.ps1` | DC01, administrador | F, G, H | Lo que ha cambiado, la firma LDAP (a mano) y la cuota a 0 |
| `cleanup.ps1` | DC01, administrador | Revertir | Equipos creados, RBCD, Shadow Credential y cuota |

```bash
./enumerate.sh empleado1 Passw0rd1
```
```powershell
.\run-attack.ps1 -Kali <IP_KALI>                 # pasos C a E
.\run-attack.ps1 -Kali <IP_KALI> -ShadowCred     # paso J (cuota a 0, firma LDAP en Ninguno)
.\cleanup.ps1                                    # en DC01; en WS01, como administrador: sc.exe delete KrbSCM
```

## Defensa
**Firma LDAP y channel binding** obligatorios (lo único que corta las dos variantes); la cuota a 0 solo corta
la de RBCD. Vigilar 4741 (equipo creado), 5136 (`msDS-AllowedToActOnBehalfOfOtherIdentity`,
`msDS-KeyCredentialLink`) y 7045 (`KrbSCM`) en WS01.
