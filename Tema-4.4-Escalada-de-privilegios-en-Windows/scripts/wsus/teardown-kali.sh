#!/usr/bin/env bash
# teardown-kali.sh — Para la cadena de ataque y restaura la red del lab (Kali).
# Uso: sudo ./teardown-kali.sh
set -uo pipefail
IFACE="${IFACE:-eth0}"; DC_IP="${DC_IP:-10.0.2.5}"; WSUS_PORT="${WSUS_PORT:-8530}"
RESTORE_FORWARD="${RESTORE_FORWARD:-1}"
[ "$(id -u)" -eq 0 ] || { echo "Ejecuta con sudo."; exit 1; }
pkill -f arpspoof 2>/dev/null && echo "arpspoof parado"
pkill -f tcpdump  2>/dev/null && echo "tcpdump parado"
pkill -f pywsus.py 2>/dev/null && echo "pywsus parado"
iptables -t nat -D PREROUTING -i "$IFACE" -p tcp -d "$DC_IP" --dport "$WSUS_PORT" -j REDIRECT --to-ports "$WSUS_PORT" 2>/dev/null \
  && echo "regla eliminada" || echo "(no habia regla)"
[ "$RESTORE_FORWARD" = "1" ] && sysctl -w net.ipv4.ip_forward=0 >/dev/null
echo "[+] Teardown completado."
