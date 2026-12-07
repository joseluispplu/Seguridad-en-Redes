# Contraseña vacía (`PASSWD_NOTREQD`)

**En la asignatura:** Tema 4.2, ejercicio «Contraseña vacía (PASSWD_NOTREQD)». Haz primero el ejercicio con
las diapositivas: los scripts repiten **los mismos pasos, con las mismas letras**, y te enseñan cada comando
antes de ejecutarlo.

## La idea
El bit `PASSWD_NOTREQD` (`0x20`, 32) de `userAccountControl` deja que una cuenta exista **sin contraseña**,
aunque la política lo prohíba. Cualquier usuario del dominio puede buscar las cuentas con el bit por LDAP. El
bit solo dice que la contraseña **puede** estar vacía: hay que probarlo.

## Laboratorio
DC01 `10.0.2.5` (`corp.local`) y Kali. Usuarios: `<tu_nombre>1` (para leer LDAP) y `<tu_nombre>2` (le
pondremos el bit sin quitarle la contraseña).

## Scripts
| Script | Dónde | Pasos | Qué hace |
|---|---|---|---|
| `setup-vulnerable.ps1` | DC01, administrador | A, B, C | Crea `sinclave` sin contraseña y con el bit; pone el bit a `<tu_nombre>2`; lista las cuentas con el bit |
| `exploit.sh` | Kali | D, E, F, G | Busca las candidatas por LDAP (`nxc` y `ldapsearch`), prueba `-p ''` por SMB y usa la cuenta que entra |
| `cleanup.ps1` | DC01, administrador | Revertir | Borra `sinclave` y quita el bit a `<tu_nombre>2` |

```powershell
.\setup-vulnerable.ps1 -Usuario2 <tu_nombre>2
```
```bash
./exploit.sh <tu_nombre>1 '<pass>' <tu_nombre>2
```
```powershell
.\cleanup.ps1 -Usuario2 <tu_nombre>2
```

## Defensa
Buscar el bit (`Get-ADUser -LDAPFilter '(userAccountControl:1.2.840.113556.1.4.803:=32)'`) y quitarlo
(`Set-ADAccountControl <usuario> -PasswordNotRequired $false`). En el DC, el evento 4738 registra el cambio
del bit y un 4624 de la cuenta desde la IP de Kali, el acceso.
