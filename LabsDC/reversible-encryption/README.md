# Laboratorio — Credential Dumping: AD Reversible Encryption

PoC educativa en un DC de laboratorio **aislado**. Demuestra cómo una cuenta con
**cifrado reversible** guarda su contraseña de forma recuperable en AD, y cómo un
**DCSync** la devuelve **en texto claro**.

MITRE: Credential Dumping (TA0006) · Modify Authentication Process **T1556.005** (Reversible Encryption).

## Idea
La propiedad `AllowReversiblePasswordEncryption` hace que AD almacene la contraseña con un
cifrado **de 2 vías** (reversible) en lugar de un hash de una sola vía. Cualquiera que pueda
hacer **DCSync** recupera la contraseña **en claro** — sin crackear nada. Windows la deja
deshabilitada por defecto; la habilitan protocolos *legacy* como **CHAP** (RRAS/IAS) o
**Digest Authentication** en IIS.

> **OJO:** la contraseña solo se guarda en claro tras un **cambio/reset posterior** a activar el flag.

## Ficheros
- `setup-vulnerable.ps1` — (Admin, en el DC) crea el usuario `reversible`, activa el cifrado
  reversible y resetea la contraseña para que quede almacenada en claro.
- `enumerate.ps1`        — (miembro del dominio) localiza las cuentas con el flag activo
  (`AllowReversiblePasswordEncryption` / bit UAC `0x80`).
- `exploit.ps1`          — (atacante con DCSync) recupera la contraseña en claro (campo
  `Primary:CLEARTEXT`) con mimikatz / Invoke-DCSync / Impacket.
- `cleanup.ps1`          — (Admin) desactiva el flag y elimina el usuario.

## Flujo
1. (Admin DC)          `.\setup-vulnerable.ps1`
2. (Miembro dominio)   `.\enumerate.ps1`
3. (Atacante DCSync)   `.\exploit.ps1`  → ver `* Primary:CLEARTEXT *`
4. (Admin DC)          `.\cleanup.ps1`

## Entorno recomendado
Tu AD de 7.3.1 (dominio `LAB.local`, DC `DC01`). Ajusta dominio/DC/credenciales del atacante
en `exploit.ps1` según tu laboratorio.

## Detección / defensa
- Mantener **deshabilitado** el cifrado reversible (cuenta y GPO *Password Policy* →
  *Store passwords using reversible encryption* = Disabled) y evitar los protocolos que lo exigen.
- Auditar cuentas con el flag:
  `Get-ADUser -LDAPFilter "(userAccountControl:1.2.840.113556.1.4.803:=128)"`.
- Vigilar la replicación anómala (**DCSync**): Event ID **4662** con los GUID de
  `DS-Replication-Get-Changes(-All)` cuando el sujeto no es un DC.
