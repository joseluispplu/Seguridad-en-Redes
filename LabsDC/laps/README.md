# Laboratorio — LAPS / ReadLAPSPassword

PoC educativa en un dominio de laboratorio **aislado**. Un usuario con permiso para **leer
`ms-Mcs-AdmPwd`** recupera la contraseña de **administrador local** de un equipo **en claro**,
sin ningún exploit.

MITRE: **T1003** (OS Credential Dumping) — lectura del atributo LAPS.

## Idea
**LAPS** (Local Administrator Password Solution) gestiona y **rota** la contraseña de admin
local de cada equipo, guardándola en el atributo `ms-Mcs-AdmPwd` (Legacy) del objeto
*computer* en AD. El atributo está protegido, pero si un principal tiene el derecho
`ReadLAPSPassword` (o "All Extended Rights") sobre ese equipo, una simple **consulta LDAP**
le devuelve la contraseña en texto claro.

## Ficheros
- `setup-vulnerable.ps1` — (Admin, DC) crea usuario `lapsreader`, una OU `LAB_LAPS` con un
  equipo sintético `LAPSCLIENT$`, le concede a `lapsreader` la lectura de `ms-Mcs-AdmPwd`
  y **siembra un valor de demo** para que la PoC devuelva algo sin un cliente LAPS real.
- `enumerate.ps1`        — (miembro del dominio) lista los equipos gestionados por LAPS.
- `exploit.sh`           — (Kali) lee la contraseña con `nxc --laps` / `GetLAPSPassword` /
  `pyLAPS` / `ldapsearch`.
- `cleanup.ps1`          — (Admin) elimina equipo, OU y usuario.

## Flujo
1. (Admin DC)          `.\setup-vulnerable.ps1`
2. (Miembro dominio)   `.\enumerate.ps1`
3. (Kali, como lector) `./exploit.sh <DC_IP> lab.local lapsreader Lab12345!`
4. (Admin DC)          `.\cleanup.ps1`

## Requisitos
**Legacy LAPS** instalado en el DC (módulo `AdmPwd.PS`, esquema extendido con
`Update-AdmPwdADSchema`). Si usas **Windows LAPS**, el atributo es `msLAPS-Password`
(con cifrado opcional): adapta el `setup`/`exploit` a los cmdlets `*-LapsAD*`.

## Detección / defensa
- Conceder lectura de `ms-Mcs-AdmPwd` solo a **grupos concretos** (mínimo privilegio),
  nunca a usuarios sueltos; revisar la arista **ReadLAPSPassword** en BloodHound.
- Migrar a **Windows LAPS** (cifrado del atributo) y auditar los accesos.
