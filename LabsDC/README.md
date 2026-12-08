# LabsDC: pruebas de concepto de ataques a Active Directory

Pruebas de concepto **educativas** para un dominio de laboratorio **aislado**. Úsalas solo en tus máquinas
virtuales, nunca en una red real.

Cada carpeta es una técnica. Hay dos tipos:

- **Adaptadas al laboratorio de la asignatura** (`corp.local`, DC01 `10.0.2.5`, WS01, WS02, `empleado1`,
  `empleado2`, `svc_sql`, `svc_web`, Windows en español). Son el ejercicio de las diapositivas en scripts,
  **con las mismas letras de paso**. Cada script enseña el comando y lo que hace, y espera un Intro antes de
  ejecutarlo. Haz primero el ejercicio a mano con las diapositivas; los scripts sirven para repetirlo, para
  preparar el laboratorio y, sobre todo, para **dejarlo como estaba** (`cleanup.ps1`).
- **Sin adaptar** (Tema 4.5): pruebas de concepto genéricas con `lab.local`, `192.168.1.10` y usuarios como
  `lowpriv`. Se adaptarán con el tema; mientras, lee la sección de abajo antes de usarlas.

Antes de lanzar cualquier script, **léelo**: son cortos.

| Fichero | Dónde se ejecuta | Qué hace |
|---|---|---|
| `README.md` | — | La idea, el laboratorio, qué hace cada script y la defensa |
| `setup-vulnerable.ps1` | El equipo que indica el README, como administrador | Deja el fallo configurado |
| `enumerate.*` | Kali o un equipo del dominio | Comprueba que el fallo está ahí |
| `exploit.sh` / `run-attack.sh` | Kali | El ataque, paso a paso |
| `cleanup.ps1` | El equipo que indica el README, como administrador | Lo deja como estaba |

**Un fallo cada vez**: monta uno, practícalo y lánzale su `cleanup.ps1` (o vuelve a la instantánea) antes del
siguiente. No dejes el DC vulnerable a todo a la vez. Haz una instantánea antes de empezar.

## Adaptadas

### Tema 4.2: enumeración

| Carpeta | Ejercicio de las diapositivas |
|---|---|
| [responder-llmnr](responder-llmnr/) | LLMNR / NBT-NS (y la defensa por GPO y DHCP) |
| [null-password](null-password/) | Contraseña vacía (`PASSWD_NOTREQD`) |

### Tema 4.3: ataques desde fuera del dominio

| Carpeta | Ejercicio de las diapositivas |
|---|---|
| [smb-relay](smb-relay/) | SMB Relay |
| [petitpotam-coercion](petitpotam-coercion/) | Coerción (la pieza del paso D de ESC8) |
| [adcs-esc8](adcs-esc8/) | Relay a AD CS (ESC8) |
| [mitm6-ipv6](mitm6-ipv6/) | mitm6 y relay a LDAPS (sin ejercicio guiado en las diapositivas) |
| [webclient-takeover](webclient-takeover/) | WebClient: de la coerción a administrador de WS01 |
| [password-spraying](password-spraying/) | Password spraying y fuerza bruta |
| [asrep-roasting](asrep-roasting/) | AS-REP Roasting |
| [kerberoasting](kerberoasting/) | Kerberoasting (normal y dirigido) |
| [zerologon](zerologon/) | Solo comprobar: el DC del laboratorio no es vulnerable |

### Tema 4.4: escalada de privilegios en Windows (la parte que usa el dominio)

Las técnicas locales (servicios, privilegios, Potato, MSI...) tienen sus laboratorios de VM suelta en
`../labs/`.

| Carpeta | Ejercicio de las diapositivas |
|---|---|
| [krbrelayup](krbrelayup/) | KrbRelayUp en WS01 (RBCD y Shadow Credentials, y qué corta cada defensa) |
| [s4u2self-iis](s4u2self-iis/) | S4U2self desde el IIS de WS02 |
| [gpp-cpassword](gpp-cpassword/) | GPP cpassword en SYSVOL |
| [wsus-http](wsus-http/) | WSUS por HTTP contra WS01 |
| [remotepotato0](remotepotato0/) | RemotePotato0 en WS01 |

## Sin adaptar

Antes de usarlas en el laboratorio de la asignatura:

- Pasa tus datos como argumentos o edita las variables del principio (`lab.local` → `corp.local`,
  `192.168.1.10` → `10.0.2.5`, `Administrator` → `Administrador`, `Domain Admins` → `Admins. del dominio`).
- Algunas (DCShadow, Skeleton Key, SSP, DSRM, Golden Certificate) tocan el DC en profundidad: lo más limpio es
  volver a la instantánea.

### Tema 4.5: post-explotación en el dominio

| Carpeta | Técnica |
|---|---|
| [evil-winrm](evil-winrm/) | Evil-WinRM y movimiento lateral por WinRM |
| [mssql-linked-servers](mssql-linked-servers/) | Servidores vinculados de SQL Server |
| [ad-acl-abuse](ad-acl-abuse/) | Abuso de ACL / ACE |
| [gpo-abuse](gpo-abuse/) | GPO editable a SYSTEM |
| [dnsadmins](dnsadmins/) | DnsAdmins a administrador del dominio |
| [laps](laps/) | LAPS / ReadLAPSPassword |
| [gmsa](gmsa/) | gMSA / ReadGMSAPassword |
| [shadow-credentials](shadow-credentials/) | Shadow Credentials (`msDS-KeyCredentialLink`) |
| [unconstrained-delegation](unconstrained-delegation/) | Delegación sin restricciones |
| [kerberos-delegation](kerberos-delegation/) | Delegación restringida (S4U) y RBCD |
| [samaccountname-spoofing](samaccountname-spoofing/) | sAMAccountName spoofing / NoPac |
| [adcs-esc1](adcs-esc1/) | AD CS ESC1: la plantilla deja elegir el sujeto |
| [adcs-esc2](adcs-esc2/) | AD CS ESC2: EKU «Any Purpose» |
| [adcs-esc4](adcs-esc4/) | AD CS ESC4: ACL abusable sobre una plantilla |
| [adcs-esc7](adcs-esc7/) | AD CS ESC7: permisos sobre la CA |
| [passthecert](passthecert/) | Pass-the-Certificate |
| [reversible-encryption](reversible-encryption/) | Contraseñas con cifrado reversible |
| [ssp-credential-dumping](ssp-credential-dumping/) | Volcado de credenciales con un SSP |
| [silver-ticket](silver-ticket/) | Silver Ticket |
| [golden-ticket](golden-ticket/) | Golden Ticket |
| [golden-certificate](golden-certificate/) | Golden Certificate |
| [adminsdholder](adminsdholder/) | Persistencia con AdminSDHolder |
| [dsrm](dsrm/) | Persistencia con la cuenta DSRM |
| [skeleton-key](skeleton-key/) | Skeleton Key |
| [dcshadow](dcshadow/) | DCShadow |
| [forest-trust-sidhistory](forest-trust-sidhistory/) | Relaciones de confianza entre bosques y SID History |
