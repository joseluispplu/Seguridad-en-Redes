# PoC2 — App admin ya corriendo en el escritorio

Variante **más simple y robusta**. Reproduce la **precondición real** de la técnica: un proceso GUI
privilegiado dejado abierto en el escritorio. El `setup` lanza el visor **elevado (admin / High IL)**
y lo deja abierto; el alumno, como usuario sin privilegios, hace **breakout** desde su `OpenFileDialog`
y obtiene una shell **administrador**.

## Uso
1. `setup-vulnerable.ps1` — (Admin) crea `lowpriv` / `Lab12345!` y abre el **visor elevado**.
2. `exploit.ps1`          — (lowpriv) guía del breakout: **Examinar… → barra de direcciones → `cmd.exe`**.
3. `cleanup.ps1`          — (Admin) cierra el visor y borra usuarios.

## Resultado esperado
La shell lanzada desde el diálogo muestra `whoami` = **administrador** (token High IL heredado del
visor), aunque iniciaras como `lowpriv`. Eso prueba que la GUI **filtra su privilegio**.

> Nota de sesión: el visor corre en la sesión interactiva del que lanzó el `setup`. El valor didáctico
> es que **un proceso de mayor privilegio que tú, accesible en tu escritorio, permite escalar** vía su
> diálogo. Para SYSTEM en lugar de admin, ver **PoC1/PoC3**.
