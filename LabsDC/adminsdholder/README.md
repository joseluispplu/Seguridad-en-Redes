# Laboratorio — AdminSDHolder (persistencia vía ACL en grupos protegidos)

PoC educativa en un lab **aislado**. `CN=AdminSDHolder` es la **plantilla de ACL** que el proceso
**SDProp** (cada ~60 min) **estampa** sobre los grupos/usuarios protegidos (Domain Admins,
Enterprise Admins, etc.). Si concedemos `GenericAll` sobre AdminSDHolder a un usuario sin
privilegios, tras SDProp ese usuario tendrá control sobre **Domain Admins** → backdoor
persistente: puede volver a meterse en el grupo aunque lo expulsen.

> MITRE ATT&CK: **T1098** / **T1222** (Account Manipulation / persistencia por ACL).

## Requisitos
- DC del laboratorio (Domain Admin para el setup).
- Módulo **ActiveDirectory** (RSAT) en el DC.

## Ficheros
- `setup-vulnerable.ps1` — (Admin DC) crea `lowpriv`, le da `GenericAll` sobre AdminSDHolder y **fuerza SDProp**.
- `enumerate.ps1`        — comprueba que la ACE se estampó en Domain Admins.
- `exploit.ps1`          — (como `lowpriv`) se añade a Domain Admins. (También vía `net rpc` / `bloodyAD` desde Kali.)
- `cleanup.ps1`          — (Admin DC) quita la ACE, fuerza SDProp para limpiar y borra la cuenta.

## Flujo
1. (Admin DC) `setup-vulnerable.ps1`
2. (DC o lowpriv) `enumerate.ps1` (espera a que SDProp estampe la ACE)
3. (como lowpriv) `exploit.ps1`
4. (Admin DC) `cleanup.ps1`

## Detección / defensa
- **Auditar la ACL de AdminSDHolder** periódicamente; cualquier ACE no estándar es sospechosa.
- SDProp **revierte** cambios de ACL no autorizados en grupos protegidos (úsalo a tu favor).
- Vigilar cambios en `nTSecurityDescriptor` de AdminSDHolder y altas en grupos protegidos (4728/4756).
