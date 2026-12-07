# Laboratorio — Abuso de Trust de Bosque (Child → Root, SID History)

PoC educativa en un bosque de laboratorio **aislado**. Escalar de **Domain Admin del dominio
hijo** a **Enterprise Admin** del bosque inyectando el SID de *Enterprise Admins* del dominio
raíz mediante **ExtraSIDs / SID History**.

MITRE: **T1134.005** (SID-History Injection) + **T1558.001** (Golden Ticket).

## Idea
Dentro de un **mismo bosque**, el trust entre el dominio hijo y el raíz es **transitivo** y
**no aplica SID filtering** (`WITHIN_FOREST`). Si eres **DA del hijo**, puedes volcar su
`krbtgt` y forjar un **Golden Ticket** del hijo añadiendo, vía **ExtraSIDs**, el SID de
`Enterprise Admins` del padre (**RID 519**). El KDC del bosque lo respeta → control del
**dominio raíz** (DCSync sobre el DC raíz). Es la escalada *intra-bosque* clásica (distinta de
la *inter-bosque*, que sí suele filtrar SIDs).

> **Topología:** bosque con **≥2 dominios** (hijo + raíz), cada uno con su DC; partes de ser
> **DA del hijo**. Sin `setup`: montar el bosque es el prerequisito. Herramientas:
> **Impacket** (secretsdump, lookupsid, ticketer), **Rubeus**, **NetExec** (`-M raisechild`).

## Ficheros
- `exploit.sh` — (Kali) volcar krbtgt del hijo → SID de Enterprise Admins del padre →
  `ticketer -extra-sid ...519` → DCSync del dominio raíz. Incluye la vía automática `raisechild`.

## Flujo
1. Ser **DA del dominio hijo**.
2. (Kali)  `./exploit.sh <DC_hijo_IP> hijo.lab.local lab.local`
3. Golden Ticket con ExtraSIDs → `secretsdump -just-dc` sobre el DC raíz.

## Detección / defensa
- **SID filtering / quarantine** en los trusts donde aplique; modelo de **Tier-0** aislado.
- Rotar **krbtgt** (x2) ante sospecha; vigilar **Event 4769** con SIDs de otro dominio y la
  creación de tickets con ExtraSIDs. Relacionado con la slide *Child-to-Root* del tema 7.3.4.
