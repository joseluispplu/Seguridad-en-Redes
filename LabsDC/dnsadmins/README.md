# Laboratorio — DnsAdmins → DomainAdmin

PoC de escalada de **miembro del grupo `DnsAdmins`** a **control del dominio** (MITRE **T1574.002 —
DLL Side-Loading** / abuso de servicio privilegiado). Requiere un **dominio AD de laboratorio
aislado** con el rol DNS en el DC. Solo educativo.

> **Técnica de DOMINIO, no de un Windows aislado:** `DnsAdmins` es un **grupo del directorio** y el
> servicio DNS vive en el **Controlador de Dominio**. Sin AD no hay grupo ni servicio que abusar.

## Técnica
El servicio **DNS** del DC (`dns.exe`) corre como **SYSTEM**. Los miembros de **`DnsAdmins`** pueden
configurar el servidor para que cargue una **DLL de plugin arbitraria** (`ServerLevelPluginDll`):

```
dnscmd <DC> /config /serverlevelplugindll C:\Windows\Temp\dnsplugin.dll
sc.exe \\<DC> stop dns  &&  sc.exe \\<DC> start dns
```

Al reiniciar el servicio, la DLL se carga **como SYSTEM en el DC** → el payload se ejecuta con control
total del dominio (añade un usuario a **Domain Admins**). `DnsAdmins` **no es** administrador del
dominio, pero esta vía lo convierte en uno.

## Topología
- **DC01** (`LAB.local`) — controlador de dominio con rol DNS (aquí se ejecuta `setup`/`cleanup`).
- **`dnsguy`** — usuario sin privilegios **miembro de DnsAdmins** (la mala config).
- **Atacante** — sesión como `dnsguy` (RDP/WinRM al DC, o un miembro del dominio).

## Herramientas (las aporta el alumno, NO se empaquetan)
- `dnsplugin.c` (incluido) compilado con **mingw**: `x86_64-w64-mingw32-gcc dnsplugin.c -shared -o dnsplugin.dll`.
- Alternativa: **msfvenom** `-p windows/x64/exec CMD='...' -f dll`.
- `dnscmd` (RSAT/rol DNS), `sc.exe` (nativos de Windows).

## Uso
1. `setup-vulnerable.ps1` — **en DC01 (Domain Admin)**: crea `dnsguy` / `Lab12345!` y lo mete en `DnsAdmins`.
2. `enumerate.ps1`        — **como `dnsguy`**: confirma la pertenencia a DnsAdmins y el servicio DNS.
3. `exploit.ps1`         — **como `dnsguy`**: guía — compilar DLL → `dnscmd /serverlevelplugindll` →
   reiniciar DNS → payload SYSTEM en el DC → `pwned` en Domain Admins.
4. `cleanup.ps1`        — **en DC01**: borra `ServerLevelPluginDll`, reinicia DNS, saca a `dnsguy` de
   DnsAdmins y borra las cuentas (`dnsguy`, `pwned`).

> La DLL no es un plugin real: el servicio DNS puede quedar en estado fallido tras cargarla, pero el
> **payload ya se ejecutó** (corre en `DLL_PROCESS_ATTACH`). `cleanup.ps1` lo deja "Running" de nuevo.

## Detección / defensa
- **Vaciar / vigilar `DnsAdmins`**: tratar la pertenencia como equivalente a Domain Admin.
- Alertar sobre escrituras en `HKLM\SYSTEM\CurrentControlSet\Services\DNS\Parameters\ServerLevelPluginDll`
  y sobre reinicios del servicio DNS (eventos 770/150 del DNS Server).
- Auditar `dnscmd /config /serverlevelplugindll`; BloodHound marca `DnsAdmins` como ruta a DA.
