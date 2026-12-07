# Laboratorio — DSRM (persistencia con la cuenta de recuperación del DC)

PoC educativa en un lab **aislado**. La cuenta **DSRM** (Directory Services Restore Mode) es el
**administrador local** de cada DC; su hash vive en la **SAM local**. Si se pone
`DsrmAdminLogonBehavior=2`, esa cuenta puede autenticarse **por red** → con su hash haces
**Pass-the-Hash** contra el DC = control del dominio, aunque cambien las credenciales del dominio.

> MITRE ATT&CK: **T1003.003 / T1556** (persistencia con cuenta DSRM).

## Ficheros
- `setup-vulnerable.ps1` — (Admin DC) pone `DsrmAdminLogonBehavior=2` e indica cómo sacar el hash DSRM.
- `enumerate.ps1`        — comprueba el valor del registro.
- `exploit.sh`           — (Kali) PtH con el hash DSRM contra el DC.
- `cleanup.ps1`          — (Admin DC) restaura el valor seguro (0).

## Flujo
1. (Admin DC) `setup-vulnerable.ps1`
2. (Kali, como DA) `secretsdump.py dom/DA@DC` → hash del `Administrator:500` de la **SAM local**.
3. (Kali) `./exploit.sh <DC_IP> <dsrm_NT_hash>`
4. (Admin DC) `cleanup.ps1`

## Detección / defensa
- Mantener `DsrmAdminLogonBehavior` en **0/ausente**; vigilar cambios en esa clave.
- Rotar la contraseña DSRM periódicamente (`ntdsutil "set dsrm password"`).
- Alertar de logons del Administrador local (RID 500) del DC por red.
