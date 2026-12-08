# GPP cpassword: contraseñas en las preferencias de GPO

**En la asignatura:** Tema 4.4, ejercicio «GPP cpassword en SYSVOL». Hazlo primero con las diapositivas; los
scripts siguen los mismos pasos (mismas letras).

## La idea
- Las **preferencias de directiva de grupo** (2008) permitían fijar la contraseña de una cuenta local en todos
  los equipos. Se guardaba en SYSVOL (`Groups.xml`, `Services.xml`...) cifrada con **AES-256 y una clave que
  Microsoft publicó**.
- SYSVOL lo lee **cualquier usuario del dominio**. MS14-025 (2014) quitó la opción, pero **no borra** los XML
  que ya había: en dominios antiguos siguen ahí.
- Como el servidor actual ya no deja crearla, el `setup` **fabrica** la preferencia con la clave pública.

## Laboratorio
Instantánea `AD-44`: DC01 y Kali. Se usa la cuenta `pepelu` / `1234` de los temas anteriores.

## Scripts
| Script | Dónde | Pasos | Qué hace |
|---|---|---|---|
| `setup-vulnerable.ps1` | DC01, administrador | A | Crea la GPO `AD44-Soporte` (sin vincular) con un `Groups.xml` antiguo |
| `exploit.sh` | Kali | B, C, D | `nxc -M gpp_password`, `Get-GPPPassword`, `gpp-decrypt` y dónde vale |
| `cleanup.ps1` | DC01, administrador | Revertir | `Remove-GPO AD44-Soporte` |

```bash
./exploit.sh empleado1 Passw0rd1 <IP_WS01> <IP_WS02>
```

## Defensa
Buscar y borrar los XML con `cpassword` en SYSVOL (`findstr /S /I cpassword \\corp.local\sysvol\*.xml`);
cambiar esas contraseñas; LAPS para las cuentas de administrador local.
