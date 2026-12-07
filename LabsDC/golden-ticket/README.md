# Laboratorio — Golden Ticket (forjar el TGT maestro del dominio)

PoC educativa en un lab **aislado**. Con el hash NT de la cuenta **krbtgt** (que se obtiene
cuando ya eres Domain Admin, normalmente vía **DCSync**) puedes **forjar un TGT** para cualquier
usuario y grupo. Es **persistencia**: funciona aunque cambien las contraseñas de los usuarios,
y no requiere contactar con el KDC para autenticar el TGT.

> MITRE ATT&CK: **T1558.001** (Golden Ticket).

## Requisitos
- DC del laboratorio + un usuario sin privilegios (lo crea el setup).
- Hash NT de **krbtgt** y **Domain SID** (los obtienes con DCSync siendo DA).
- Kali con **Impacket** (`ticketer.py`, `psexec.py`, `secretsdump.py`).

## Ficheros
- `setup-vulnerable.ps1` — (Admin DC) crea `lowpriv`, un recurso `C:\DA-Only` solo para Domain
  Admins (prueba del acceso) e imprime el Domain SID y cómo sacar el hash de krbtgt.
- `exploit.sh`           — (Kali) forja el Golden Ticket y lo usa (Pass-the-Ticket) contra el DC.
- `cleanup.ps1`          — (Admin DC) borra los artefactos y recuerda la defensa (rotar krbtgt x2).

## Flujo
1. (Admin DC) `setup-vulnerable.ps1` → anota Domain SID y dominio.
2. (Kali, como DA o tras DCSync) `secretsdump.py <dom>/<DA>@<DC> -just-dc-user krbtgt`.
3. (Kali) `./exploit.sh <dom> <DC_FQDN> <DomainSID> <krbtgt_NT_hash>`.
4. (Admin DC) `cleanup.ps1`.

## Detección / defensa
- **Rotar krbtgt dos veces** (invalida todos los Golden Tickets); hacerlo periódicamente.
- TGT con vida anómala (mimikatz pone 10 años por defecto) → evento 4769 sin 4768 previo.
- Proteger el acceso a NTDS.dit / DCSync (vigilar `DS-Replication-Get-Changes`).
- Cuentas de Domain Admins en **Protected Users** y mínimo privilegio.
