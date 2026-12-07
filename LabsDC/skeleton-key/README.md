# Laboratorio — Skeleton Key (contraseña maestra en el DC)

> ⚠️ **AVISO**: esta PoC **parchea el LSASS del controlador de dominio en memoria**. Ejecútala
> **solo en una VM totalmente AISLADA**. La bloquean/detectan **LSA Protection (RunAsPPL)** y
> **Credential Guard**, y la marca el **EDR/AV**. Para limpiarla hay que **REINICIAR el DC**.

PoC educativa. **Skeleton Key** (mimikatz `misc::skeleton`) no es una vulnerabilidad explotable
desde abajo, sino una **técnica de persistencia/backdoor** que ejecuta quien **ya es Domain
Admin**. Inyecta una **contraseña maestra** válida para **cualquier cuenta del dominio**, que
**convive** con la contraseña real de cada usuario (no la cambia) → muy **sigilosa**.

> MITRE ATT&CK: **T1556.001** (Modify Authentication Process: Domain Controller Authentication).

## ¿En qué consiste y cómo funciona?
- Requiere **Domain Admin / SYSTEM en el DC** (es post-explotación, no una escalada).
- mimikatz **parchea el proceso LSASS del DC** en memoria, en el camino de autenticación
  Kerberos/NTLM: engancha las funciones de cifrado (sobre todo **RC4_HMAC**) para que, además
  del hash real del usuario, se acepte el hash de una **clave conocida por el atacante**.
- Contraseña maestra **por defecto: `mimikatz`** (hash NTLM `60BA4FCADC466C7A033C178194C03DF6`).
- Después te autenticas como **cualquier usuario** (incl. `Administrator`) usando **su nombre +
  la contraseña `mimikatz`**, y la víctima **sigue** entrando con su contraseña real.

## Limitaciones (importantes)
- Vive **solo en memoria del LSASS del DC** → **se pierde al reiniciar** (hay que reinyectarla;
  por eso suele combinarse con otra persistencia).
- Por defecto solo afecta a **RC4**; las cuentas/servicios que **fuerzan AES** pueden resistir
  (mimikatz intenta un *downgrade*).
- En un bosque con varios DC hay que aplicarla en **cada DC**.

## Ficheros
- `setup-vulnerable.ps1` — (Admin DC) comprueba precondiciones (RunAsPPL/Credential Guard) y crea una cuenta de prueba.
- `enumerate.ps1`        — indica si el DC es susceptible o si skeleton key sería bloqueada.
- `exploit.ps1`          — **guía interactiva**: `privilege::debug` + `misc::skeleton` y cómo usar la pass maestra.
- `cleanup.ps1`          — borra la cuenta de prueba y **reinicia el DC** (única limpieza fiable).

## Flujo
1. (Admin DC) `setup-vulnerable.ps1` → confirma que LSASS NO está protegido.
2. (Admin DC) `exploit.ps1` → en mimikatz: `privilege::debug` ; `misc::skeleton`.
3. Desde cualquier equipo: login como cualquier usuario con la contraseña **`mimikatz`**
   (`smbclient //DC/C$ -U DOM/Administrator%mimikatz`).
4. (Admin DC) `cleanup.ps1` → **reiniciar el DC**.

## Detección / defensa
- **LSA Protection (RunAsPPL=1)** y **Credential Guard** en los DC → impiden el parcheo de LSASS.
- Monitorizar **accesos a LSASS** y firmas de **mimikatz**; **EDR**.
- **Deshabilitar RC4** / forzar **AES** en Kerberos (reduce el efecto).
- **Reiniciar** el DC la elimina; alertar de inicios de sesión que usen el hash de la skeleton key.
