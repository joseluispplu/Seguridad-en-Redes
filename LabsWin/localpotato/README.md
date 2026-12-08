# Laboratorio — LocalPotato (CVE-2023-21746) + DLL Hijacking

PoC **educativa** de la cadena *LocalPotato → DLL Hijacking* en una VM de Windows
**aislada** y **sin el parche de enero/2023**. Solo para uso autorizado en laboratorio.

> ⚠️ LocalPotato abusa de una vulnerabilidad ya **parcheada** por Microsoft
> (CVE-2023-21746). En una VM actualizada NO funcionará: para el lab usa una
> imagen sin actualizar (snapshot), y restaura el snapshot al terminar.

## Idea de la técnica
A diferencia de los *Potato* clásicos (que abusan de `SeImpersonate` para robar un
token), **LocalPotato** es una *reflexión local de NTLM*: engaña a un proceso
privilegiado para que se autentique contra un servidor del atacante y reusa esa
autenticación contra un servicio local (SMB / `C$`). El resultado es una primitiva de
**escritura arbitraria de ficheros como `NT AUTHORITY\SYSTEM`** — incluso desde un
usuario sin privilegios.

Una escritura no es ejecución. Aquí la convertimos con **DLL Hijacking**: escribimos
la DLL maliciosa, *como SYSTEM*, dentro de una carpeta protegida (que el usuario normal
NO puede escribir) de la que un servicio SYSTEM carga una DLL por nombre. Al arrancar el
servicio, ejecuta nuestro `DllMain` como SYSTEM.

```
[user] --LocalPotato (NTLM reflection)--> escribe C:\PrivSvc\hijackme.dll  (como SYSTEM)
                                           (la ACL de la carpeta NO deja al user escribir;
                                            LocalPotato la sortea escribiendo como SYSTEM)
[SCM]  --arranca el servicio SYSTEM--> LoadLibrary("hijackme.dll") -> DllMain -> SYSTEM
```

## Requisitos
- VM Windows **sin parchear** (anterior al fix de CVE-2023-21746).
- Binario **oficial** `LocalPotato.exe` (release de los autores: decoder-it / splinter_code).
  Este lab NO incluye ni reimplementa el exploit: solo lo orquesta como bloque.

## Ficheros
- `setup-vulnerable.ps1` — (Admin) crea `C:\PrivSvc` (escribible **solo** por Admin/SYSTEM),
  compila un `VulnApp.exe` que hace `LoadLibrary("hijackme.dll")` y lo instala como servicio SYSTEM.
- `payload.c`            — fuente de la DLL maliciosa (payload en `DllMain`).
- `run-localpotato.ps1`  — (lowpriv) demuestra que el user NO puede escribir en `C:\PrivSvc`,
  usa `LocalPotato.exe` para escribir ahí `hijackme.dll` como SYSTEM y dispara el servicio.
- `cleanup.ps1`          — (Admin) elimina servicio, carpeta y usuario.

## Compilar la DLL (en Kali / host con mingw)
```bash
x86_64-w64-mingw32-gcc payload.c -shared -o hijackme.dll
# o:  msfvenom -p windows/x64/exec CMD='net user pwned P@ssw0rd123! /add' -f dll -o hijackme.dll
```
Lleva `hijackme.dll` y `LocalPotato.exe` junto a `run-localpotato.ps1` en la víctima.

## Flujo
1. (Admin)    `setup-vulnerable.ps1`
2. Compila `hijackme.dll`; copia `hijackme.dll` y `LocalPotato.exe` a la carpeta del lab.
3. (lowpriv)  `run-localpotato.ps1`  → usuario `pwned` / `P@ssw0rd123!` en administradores.
4. (Admin)    `cleanup.ps1`  (o restaura el snapshot).

## Variante: LocalPotato + .SCF
En vez de DLL hijacking, se puede usar la escritura SYSTEM para dejar un fichero `.SCF`
en una carpeta que un proceso privilegiado recorra (p. ej. un recurso navegado por un
servicio/usuario con más privilegios), forzando una autenticación o la carga de un icono
controlado por el atacante. La cadena más fiable y demostrable en lab es la de DLL hijacking.

## Detección / defensa
- Parche de **CVE-2023-21746** (lo cierra de raíz).
- Endurecer **NTLM**: firmar SMB, EPA, restringir NTLM; vigilar autenticaciones NTLM locales anómalas.
- ACLs correctas y rutas de servicio no escribibles; Process Monitor (`NAME NOT FOUND` + `.dll`).
- MITRE ATT&CK: T1574.001 (DLL Search Order Hijacking) · T1212 (Exploitation for Credential/Privilege).

## Fuente
TFM «Evaluación de Active Directory» — Marcos Seisdedos Joa (2023).
LocalPotato — A. Pierini (decoder) y A. Cocomazzi (splinter_code), `localpotato.com`.
