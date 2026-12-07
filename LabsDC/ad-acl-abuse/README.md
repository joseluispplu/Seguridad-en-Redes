# Laboratorio — Abuso de ACLs / ACEs en Active Directory

PoC de las **rutas de ataque por permisos sobre objetos de AD** (ACEs estilo **BloodHound**), MITRE
**T1222.001 / T1098 / T1003.006**. Requiere un **dominio AD de laboratorio aislado**. Solo educativo.

> **Técnica de DOMINIO, NO de un Windows aislado:** se abusan los **permisos (DACL) de objetos del
> directorio** (usuarios, grupos, el propio dominio). Complementa el GenericWrite-sobre-equipo del lab
> `kerberos-delegation` (RBCD).

## Las 5 técnicas (un ACE mal puesto = un camino a privilegios)
| ACE que tiene `lowpriv` | Sobre | Ataque | Exploit |
|---|---|---|---|
| **ForceChangePassword** | `victim` | resetear su contraseña sin saber la actual | `exploit-forcechangepassword.ps1` |
| **WriteProperty(member)** | `Domain Admins` | **AddMember**: meterse en el grupo → DA | `exploit-addmember.ps1` |
| **WriteDacl** | objeto de dominio | auto-concederse **DCSync** → todos los hashes | `exploit-writedacl-dcsync.ps1` |
| **GenericAll** / **WriteOwner** | `svc_takeover` / `svc_owner` | **takeover** del objeto | `exploit-genericall-writeowner-takeover.ps1` |
| **GenericWrite** | `svc_kerb` | **Targeted Kerberoast** (fijar SPN → tostar) | `exploit-targeted-kerberoast.ps1` |

## Uso
1. `setup-vulnerable.ps1` — **en DC01 (DA)**: crea `lowpriv` + objetivos y le concede los 5 ACEs.
2. `enumerate.ps1`        — **como `lowpriv`**: localiza los ACEs peligrosos que tiene (o PowerView
   `Find-InterestingDomainAcl` / BloodHound).
3. `exploit-*.ps1`        — **como `lowpriv`**: una guía por técnica (PowerView / AD module / Impacket /
   Rubeus / bloodyAD).
4. `cleanup.ps1`         — **en DC01**: revierte todos los ACEs (incl. el DCSync auto-concedido), saca a
   `lowpriv` de Domain Admins, limpia SPN y borra las cuentas.

## Herramientas (las aporta el alumno, NO se empaquetan)
- **PowerView** (PowerSploit), **Rubeus**, **mimikatz**.
- **Impacket** (`secretsdump.py`, `GetUserSPNs.py`, `owneredit.py`, `dacledit.py`, `targetedKerberoast.py`).
- **bloodyAD**, y **BloodHound** para *descubrir* las rutas (aristas ForceChangePassword/AddMember/
  WriteDacl/GenericAll/Owns/GenericWrite).

## Detección / defensa
- Auditar y minimizar ACEs no estándar sobre objetos sensibles (usuarios privilegiados, grupos, dominio):
  revisar **WriteDacl/WriteOwner/GenericAll/GenericWrite** y derechos extendidos (ForceChangePassword,
  DS-Replication-*). BloodHound/PingCastle los marcan.
- **Protected Users** / **AdminSDHolder** (SDProp) en cuentas privilegiadas; alertar Event ID 4670/4738/5136.
- Tras un DCSync: **rotar krbtgt dos veces**.
