#!/usr/bin/env bash
# enumerate.sh  (Kali) -- paso A del ejercicio KrbRelayUp (Tema 4.4).
# Uso: ./enumerate.sh empleado1 Passw0rd1
U="${1:?usuario}"; P="${2:?contrasena}"; DC=10.0.2.5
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

paso A1 "Cuota de equipos que puede crear un usuario (MachineAccountQuota; por defecto 10)" \
  "nxc ldap $DC -u '$U' -p '$P' -M maq"
paso A2 "Firma LDAP y channel binding del DC (si no son obligatorios, el relay a LDAP funciona)" \
  "nxc ldap $DC -u '$U' -p '$P' -M ldap-checker"
echo; echo "[i] Cuota > 0 y firma LDAP no obligatoria -> WS01 es vulnerable: run-attack.ps1 en WS01."
