#!/usr/bin/env bash
# enumerate.sh  (Kali) -- comprobar Zerologon en DC01 sin explotarlo.
# --- comun a los scripts de Kali: ensena cada comando y pide Intro antes de ejecutarlo ---
paso() {  # paso <letra> <que hace> <comando>
  echo; echo "[$1] $2"; echo "    \$ $3"
  read -rp "    Intro para ejecutarlo, s para saltarlo, Ctrl+C para salir: " r
  [ "$r" = "s" ] || eval "$3"
}
otra_terminal() {  # otra_terminal <letra> <que hace> <comando>
  echo; echo "[$1] $2"; echo "    En OTRA terminal, y dejalo corriendo:"; echo "    \$ $3"
  read -rp "    Intro cuando este escuchando: " _
}
paso 1 "NetExec intenta la autenticacion de Netlogon con credencial de ceros (no cambia nada)" \
  "nxc smb 10.0.2.5 -u '' -p '' -M zerologon"
echo "    Esperado en DC01 (Server 2022): no vulnerable."
