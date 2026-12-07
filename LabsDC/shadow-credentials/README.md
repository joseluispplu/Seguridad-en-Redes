# Laboratorio — Shadow Credentials (abuso de msDS-KeyCredentialLink)

PoC educativa en un lab **aislado** con **AD CS / PKINIT** operativo. Si tienes
`GenericWrite`/`GenericAll` sobre un objeto (usuario o equipo), puedes escribir en su atributo
**`msDS-KeyCredentialLink`** una clave pública que controlas. Con la clave privada pides un
**TGT por PKINIT** y, vía **UnPAC-the-hash**, recuperas el **hash NT** de la víctima — sin
cambiar su contraseña y sin que se entere.

> MITRE ATT&CK: **T1556** / **T1649** (Modify Authentication Process / certificados).

## Requisitos
- DC con **AD CS** (PKINIT) operativo.
- Kali con **pyWhisker** y **Certipy** (o **PKINITtools**: `gettgtpkinit.py`, `getnthash.py`).

## Ficheros
- `setup-vulnerable.ps1` — (Admin DC) crea `lowpriv` y `victima`, y da a `lowpriv` **GenericWrite** sobre `victima`.
- `exploit.sh`           — (Kali) `pywhisker --action add` → `certipy auth` (PKINIT) → hash NT de `victima`.
- `cleanup.ps1`          — (Admin DC) limpia `msDS-KeyCredentialLink`, quita la ACE y borra cuentas.

## Flujo
1. (Admin DC) `setup-vulnerable.ps1`
2. (Kali) `./exploit.sh <DC_IP> <dom> lowpriv <pass> victima`
3. (Admin DC) `cleanup.ps1`

## Detección / defensa
- Auditar escrituras en **`msDS-KeyCredentialLink`** (evento **5136**).
- Revisar quién tiene **GenericWrite/GenericAll** sobre usuarios y equipos (BloodHound).
- En entornos con Windows Hello for Business, distinguir claves legítimas de las inyectadas.
