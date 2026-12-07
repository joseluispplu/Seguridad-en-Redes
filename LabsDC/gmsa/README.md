# Laboratorio — gMSA / ReadGMSAPassword

PoC educativa en un dominio de laboratorio **aislado**. Si un principal tiene el derecho de
**leer la contraseña gestionada** de una **gMSA**, obtiene su **hash NT** y con él puede
autenticarse (Pass-the-Hash) o forjar tickets.

MITRE: **T1003.006** (OS Credential Dumping: DCSync-adjacent) / abuso de `ReadGMSAPassword`.

## Idea
Una **Group Managed Service Account (gMSA)** tiene una contraseña larguísima que AD **rota
automáticamente** y guarda en el atributo `msDS-ManagedPassword`. Solo los principals de
`PrincipalsAllowedToRetrieveManagedPassword` pueden leerla. Si por error ese permiso recae
en un **usuario de bajo privilegio** (o un grupo que lo contiene), ese usuario recupera el
**hash NT** de la cuenta de servicio — a menudo con privilegios interesantes.

## Ficheros
- `setup-vulnerable.ps1` — (Admin, DC) crea la KDS Root Key (antedatada), un grupo
  `gMSA_Readers` con `lowpriv` dentro, y la gMSA `svc_gmsa$` cuya lectura se concede a ese grupo.
- `enumerate.ps1`        — (miembro del dominio) lista las gMSA y quién puede leerlas.
- `exploit.sh`           — (Kali) `gMSADumper.py` / `nxc --gmsa` → hash NT → Pass-the-Hash.
- `cleanup.ps1`          — (Admin) elimina la gMSA y el grupo (deja la KDS Root Key).

## Flujo
1. (Admin DC)          `.\setup-vulnerable.ps1`
2. (Miembro dominio)   `.\enumerate.ps1`
3. (Kali, como lowpriv)`./exploit.sh <DC_IP> lab.local lowpriv Lab12345!`
4. (Admin DC)          `.\cleanup.ps1`

## Requisitos
Dominio del módulo 7.3.1. Herramientas externas que descarga el alumno:
**gMSADumper** (Linux) o **DSInternals** (Windows), NetExec.

## Detección / defensa
- Restringir `PrincipalsAllowedToRetrieveManagedPassword` a **hosts/servicios concretos**,
  nunca a usuarios o grupos amplios.
- Revisar la arista **ReadGMSAPassword** en BloodHound periódicamente.
