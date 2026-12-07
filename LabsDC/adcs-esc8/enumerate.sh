#!/usr/bin/env bash
# enumerate.sh  (Kali) -- paso B del ejercicio ESC8 (Tema 4.3).
# Uso: ./enumerate.sh <tu_nombre>1 '<pass>'
U="${1:?usuario}"; P="${2:?contrasena}"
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
paso B "Certipy busca CA y plantillas vulnerables: en la CA debe salir 'Web Enrollment ... Enabled' y ESC8" \
  "certipy-ad find -u '$U@corp.local' -p '$P' -dc-ip 10.0.2.5 -vulnerable -stdout"
