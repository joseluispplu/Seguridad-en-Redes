# Laboratorio — Silver Ticket (TGS de servicio forjado)

PoC educativa en un lab **aislado**. Con el **hash NT de una cuenta de servicio** puedes forjar
un **TGS** (ticket de servicio) para su SPN suplantando a cualquier usuario. A diferencia del
Golden Ticket, **no se contacta con el DC** al usar el ticket: solo hablas con el servicio →
muy sigiloso. Aquí lo encadenamos con **Kerberoasting**: la cuenta tiene contraseña débil, se
crackea y de ella se deriva el hash NT.

> MITRE ATT&CK: **T1558.002** (Silver Ticket) + **T1558.003** (Kerberoasting).

## Requisitos
- DC del laboratorio (idealmente con un servicio real, p. ej. MSSQL, para probar el acceso).
- Un usuario de dominio cualquiera (para kerberoastear).
- Kali con **Impacket** (`GetUserSPNs.py`, `ticketer.py`, `mssqlclient.py`) y **hashcat**.

## Ficheros
- `setup-vulnerable.ps1` — (Admin DC) crea `svc_mssql` con SPN y **contraseña débil** (kerberoasteable).
- `exploit.sh`           — (Kali) kerberoast → crack → derivar hash NT → forjar el Silver Ticket.
- `cleanup.ps1`          — (Admin DC) quita el SPN y borra la cuenta.

## Flujo
1. (Admin DC) `setup-vulnerable.ps1` (ajusta `$Spn` al FQDN real del DC).
2. (Kali) `./exploit.sh <dom> <DC_IP> <usuario> <pass> <DomainSID> <SPN>`.
3. Crackea el hash (`hashcat -m 13100`), introduce el hash NT cuando lo pida.
4. Usa el ticket contra el servicio (`mssqlclient -k -no-pass …`).
5. (Admin DC) `cleanup.ps1`.

## Detección / defensa
- **Contraseñas largas / gMSA** en cuentas de servicio (rompe el kerberoast).
- Monitorizar 4769 con cifrado **RC4** (0x17) y peticiones TGS masivas.
- Activar la **firma del PAC** (KB5008380 / KB5020805) contra tickets forjados.
- Cambiar la contraseña del servicio invalida cualquier Silver Ticket previo.
