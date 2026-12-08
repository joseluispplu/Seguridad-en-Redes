# Variantes Potato — PoC por herramienta

Todas las Potato comparten **el mismo prerrequisito** (`SeImpersonatePrivilege`) y **el mismo
montaje**: usa el setup de **`../poc2-grant/`** (concede SeImpersonate a `lowpriv`) o el foothold
realista de **`../poc1-service-account/`**. Lo único que cambia es **el binario y sus requisitos**.
PrintSpoofer ya tiene su PoC dedicada en `../poc3-printspoofer/`.

> El alumno **descarga** la herramienta (no se empaqueta). Payload de prueba en todos:
> crear `pwned`/`P@ssw0rd123!` en administradores (demuestra SYSTEM).

## Qué Potato y cuándo
| Variante | Cuándo funciona | Requisito extra | PoC |
|---|---|---|---|
| **PrintSpoofer** | Spooler activo (Win10/11/Server) | servicio Print Spooler | `poc3-printspoofer/` |
| **GodPotato** | moderna (Win8–11 / 2012–2022), sin Spooler | .NET 3.5–4.x, DCOM/RPC | `exploit-godpotato.ps1` |
| **JuicyPotato** | **antiguos** (< Win10 1809 / < Server 2019) | **CLSID** válido + COM | `exploit-juicypotato.ps1` |
| **RoguePotato** | moderna | **redirector OXID** en puerto 135 | `exploit-roguepotato.ps1` |
| RottenPotato / Hot / Lonely | obsoletas | — | solo teoría (deck) |
| EfsPotato / SharpEfsPotato / MultiPotato | coerción MS-EFSR | — | solo teoría (deck) |

## Descargas
- GodPotato: github.com/BeichenDream/GodPotato
- JuicyPotato: github.com/ohpe/juicy-potato  ·  CLSIDs: ohpe.it/juicy-potato/CLSID/
- RoguePotato: github.com/antonioCoco/RoguePotato  (+ `socat` para el redirector)

## Uso
1. `..\poc2-grant\setup-win10.ps1` (o win11) — concede SeImpersonate; entra como lowpriv **por WinRM**.
2. `enumerate` (en `poc2-grant`) — confirma `whoami /priv` → SeImpersonatePrivilege.
3. `exploit-<variante>.ps1` — lanza la herramienta de esa variante.
4. `..\poc2-grant\cleanup.ps1` — revoca el privilegio y limpia.
