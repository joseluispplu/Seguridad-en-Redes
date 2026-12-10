#!/usr/bin/env bash
# setup-pywsus-kali.sh — Prepara pywsus en Kali (ejecutar UNA sola vez).
# Laboratorio VirtualBox AISLADO y AUTORIZADO. Material docente. No usar fuera de ese entorno.
# Hace: clona pywsus, crea el venv, instala requirements + lxml, baja PsExec64.exe y
#       aplica el parche del 404 (responder 404 a los GET que no son del .exe).
# Uso:  ./setup-pywsus-kali.sh [RUTA]   (por defecto ~/lab-44/pywsus)
set -euo pipefail

DIR="${1:-$HOME/lab-44/pywsus}"
mkdir -p "$(dirname "$DIR")"

[ -d "$DIR/.git" ] || git clone https://github.com/GoSecure/pywsus "$DIR"
cd "$DIR"

[ -d venv ] || python3 -m venv venv
# shellcheck disable=SC1091
. venv/bin/activate
pip install -q -r requirements.txt
pip install -q lxml                       # bs4(..,"xml") lo necesita; requirements no lo trae
[ -f PsExec64.exe ] || wget -q https://live.sysinternals.com/PsExec64.exe

# Parche idempotente: pywsus no contesta a los GET que no son del .exe (p. ej. /selfupdate/...)
# y el cliente lo da por caído. Le añadimos un 404 para que el escaneo continúe.
python3 - <<'PY'
p = 'pywsus.py'; s = open(p).read()
if 'send_response(404)' not in s:
    marker = '\n    def do_POST(self):'
    block = ("\n        else:\n"
             "            self.send_response(404)\n"
             "            self.send_header('Content-Length', '0')\n"
             "            self.end_headers()\n")
    assert marker in s, "no encuentro do_POST en pywsus.py"
    s = s.replace(marker, block + marker, 1)
    open(p, 'w').write(s)
    print('[+] parche 404 aplicado')
else:
    print('[=] parche 404 ya presente')
PY

python3 -m py_compile pywsus.py && echo "[+] pywsus listo en $DIR"
echo "    Siguiente: sudo ./deploy-kali.sh"
