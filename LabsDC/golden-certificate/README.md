# Laboratorio — Golden Certificate (persistencia robando la clave de la CA)

PoC educativa en un lab **aislado** con **AD CS**. Tras comprometer la CA, robas su **clave
privada** (`certutil -backupKey` / `certipy ca -backup`) y forjas **offline** certificados
válidos para cualquier usuario → autenticas por **PKINIT**. Persistencia total que **sobrevive a
cambios de contraseña**; solo se corta **renovando la CA**.

> MITRE ATT&CK: **T1649** (Steal or Forge Authentication Certificates).

## Ficheros
- `setup-vulnerable.ps1` — documenta cómo robar la clave de la CA (requiere DA/admin de la CA).
- `exploit.sh`           — (Kali) `certipy forge` con la clave de la CA + `certipy auth` (PKINIT).
- `cleanup.ps1`          — borra backups locales y recuerda la defensa (renovar la CA).

## Flujo
1. (CA, DA) `certutil -backupKey C:\ca-backup`  (o `certipy ca -backup`).
2. (Kali) `./exploit.sh ca.pfx <dom> <DC_IP> administrator`.
3. (CA) `cleanup.ps1`.

## Detección / defensa
- Proteger la **clave de la CA** (HSM); auditar exportaciones/backups de la CA.
- Si se compromete: **renovar la CA** (nueva clave) y reemitir; vigilar PKINIT anómalo.
