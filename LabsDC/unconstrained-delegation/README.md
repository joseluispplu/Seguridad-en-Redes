# Laboratorio — Unconstrained Delegation (dominio AD)

PoC de escalada a **Domain Admin** abusando de **delegación Kerberos NO restringida** (MITRE
**T1558** / Kerberos delegation). Requiere un **dominio AD de laboratorio aislado**. Solo educativo.

> **Esto NO es privesc local de una VM.** Es una técnica de **dominio**. Necesitas el AD del módulo
> 7.3.1 (un **DC** + un **host miembro**), ser **admin/SYSTEM en el host** marcado con delegación no
> restringida, y **herramientas externas** (Rubeus, mimikatz, SpoolSample/Coercer) que descarga el alumno.

## Idea
Un host (o cuenta) con **Unconstrained Delegation** (`TrustedForDelegation`, flag UAC
`TRUSTED_FOR_DELEGATION = 0x80000`) **almacena en memoria el TGT** de cualquier principal que se
autentique contra él. Si controlas ese host: fuerzas a que el **DC se autentique** (Printer Bug /
coerción), capturas el **TGT del DC$** y lo reutilizas para **DCSync** → krbtgt → Domain Admin.

## Topología
- **DC01** — controlador de dominio (p. ej. `LAB.local`).
- **WEB01** — host miembro donde tienes admin/SYSTEM (el "host comprometido"), que marcaremos como
  unconstrained.
- **ATACANTE** (opcional) — Kali/host con `printerbug.py`/Coercer si prefieres coaccionar desde fuera.

## Herramientas (las descarga el alumno, NO se empaquetan)
- Rubeus: github.com/GhostPack/Rubeus
- mimikatz: github.com/gentilkiwi/mimikatz
- SpoolSample: github.com/leechristensen/SpoolSample  (o Coercer / printerbug.py)

## Uso
1. `setup-vulnerable.ps1`  — **en DC01 (Domain Admin)**: marca WEB01 con `TrustedForDelegation`.
2. `enumerate.ps1`         — **en WEB01 / cualquier miembro**: localiza cuentas con delegación no restringida.
3. `exploit.ps1`           — **en WEB01 (admin/SYSTEM)**: Rubeus monitor → coerción del DC → captura
   TGT de DC01$ → PtT → DCSync de krbtgt → Domain Admin.
4. `cleanup.ps1`           — **en DC01**: quita `TrustedForDelegation` de WEB01.

## Detección / defensa
- Marca como **"Account is sensitive and cannot be delegated"** las cuentas privilegiadas; grupo
  **Protected Users**.
- Evita Unconstrained; usa **Constrained / RBCD** con control. Audita
  `Get-ADComputer -Filter {TrustedForDelegation -eq $true}`.
- Deshabilita el **Print Spooler** en los DC (mata el Printer Bug). Monitoriza coerción (4624/TGT).
