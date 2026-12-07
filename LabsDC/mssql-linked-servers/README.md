# Laboratorio — MS SQL Linked Servers

PoC educativa en un laboratorio **aislado**. Saltar de un **SQL Server** a otro usando los
**linked servers** preconfigurados (a menudo con más privilegios) hasta ejecutar comandos.

MITRE: **T1210** (Exploitation of Remote Services) / abuso de configuración SQL.

## Idea
Los **linked servers** permiten a una instancia SQL consultar otra. Si el enlace está mapeado
a una cuenta con más privilegios (típico: **sa**) y tiene **rpc out**, puedes ejecutar
`EXEC(...) AT <enlace>` en el destino con esos privilegios — incluyendo habilitar y usar
**xp_cmdshell** para RCE. Encadenando enlaces (`Get-SQLServerLinkCrawl`) se llega lejos, y en
un dominio los SQL suelen correr como cuentas de servicio interesantes.

> **Topología:** Kali + **≥2 SQL Server** enlazados (uno de ellos alcanzable con un login de
> bajo privilegio). Herramientas: **impacket-mssqlclient**, **PowerUpSQL**.

## Ficheros
- `setup-vulnerable.sql` — (en el SQL origen, sysadmin) crea login `webapp`, un linked server a
  `SQL02` mapeado a `sa` y habilita `rpc out`.
- `exploit.sh`           — (Kali) `mssqlclient` → `enum_links` → `use_link` → `EXEC ... AT` →
  `xp_cmdshell`.
- `cleanup.sql`          — (SQL origen) elimina el enlace y el login.

## Flujo
1. (SQL origen)  ejecutar `setup-vulnerable.sql`
2. (Kali)        `./exploit.sh <SQL_IP> lab.local webapp Passw0rd!`
3. En la shell SQL → `use_link SQL02` → habilitar/usar `xp_cmdshell` → `whoami`
4. (SQL origen)  ejecutar `cleanup.sql`

## Detección / defensa
- Minimizar **linked servers**; no mapearlos a **sa** (usar cuentas de mínimo privilegio).
- **Deshabilitar xp_cmdshell**; ejecutar SQL con cuentas de servicio acotadas (gMSA).
- Auditar `sp_addlinkedserver` y ejecuciones de `xp_cmdshell`.
