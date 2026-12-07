# Laboratorio — sAMAccountName Spoofing / noPac

PoC de escalada a **Domain Admin** abusando de **sAMAccountName Spoofing** (MITRE **T1558**;
**noPac** = **CVE-2021-42278** + **CVE-2021-42287**). Requiere un **dominio AD de laboratorio
aislado**. Solo educativo.

> **Técnica de DOMINIO, NO de un Windows aislado:** abusa de Kerberos y de cómo el KDC resuelve
> nombres de cuenta. Sin AD/DC no existe.

## Técnica
Encadena dos fallos:
- **CVE-2021-42278** — Windows no forzaba que el `sAMAccountName` de una **cuenta de equipo** acabara
  en `$`. Un usuario con `MachineAccountQuota > 0` crea una cuenta de equipo y la **renombra al nombre
  de un DC** (p. ej. `DC01`, sin `$`).
- **CVE-2021-42287** — al pedir un TGS con un nombre que el KDC **no encuentra**, este **añade `$`** y
  resuelve hacia la cuenta del **DC**. 

Flujo: crear `EVILPC$` → renombrar su `sAMAccountName` a `DC01` → pedir **TGT** (como `DC01`) →
renombrar la cuenta **de vuelta** (para que `DC01` ya no exista como tal) → **S4U2self** impersonando
`Administrator` → **TGS** de servicio en el DC como Administrator → **DCSync** (vuelca NTDS) → **DA**.

## Condiciones (precondición del lab)
1. **DC sin parchear** (parche de noviembre-2021). El `setup` **no** puede "recrear" la vuln en un DC
   parcheado: el lab asume un DC vulnerable.
2. **`ms-DS-MachineAccountQuota > 0`** (default 10) — el `setup` lo garantiza.

## Topología
- **DC01** (`LAB.local`) — controlador de dominio **sin parchear** (aquí `setup`/`cleanup`).
- **`lowpriv`** — usuario de dominio sin privilegios (el atacante).
- **Atacante** — Kali con Impacket (o Windows con Powermad/Rubeus).

## Uso
1. `setup-vulnerable.ps1` — **en DC01 (DA)**: crea `lowpriv` y garantiza `MachineAccountQuota=10`.
2. `enumerate.ps1`        — **como `lowpriv`**: confirma MAQ>0 y localiza el DC objetivo.
3. `exploit.ps1`         — **como `lowpriv`**: guía — `noPac.py` (todo-en-uno) o la cadena manual
   Impacket (addcomputer → rename → getTGT → rename → getST -self -impersonate → secretsdump).
4. `cleanup.ps1`        — **en DC01**: borra la cuenta de equipo del ataque (`EVILPC$`) y `lowpriv`.

## Herramientas (las aporta el alumno, NO se empaquetan)
- **noPac.py** — github.com/Ridter/noPac (escaneo + explotación + DCSync/shell).
- **Impacket** (addcomputer.py, getTGT.py, getST.py, secretsdump.py).
- **Powermad** + **Rubeus** (variante Windows).

## Detección / defensa
- **Parchear** los DC (KB de noviembre-2021) — corrige ambos CVE.
- **`ms-DS-MachineAccountQuota = 0`** (que solo los admins creen cuentas de equipo).
- Alertar sobre **eventos 4741/4743** (creación/cambio de cuenta de equipo) y **4781** (rename), y
  sobre TGS con nombres de cuenta anómalos. BloodHound/PingCastle marcan MAQ alto.
