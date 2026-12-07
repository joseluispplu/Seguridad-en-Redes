#!/usr/bin/env bash
# restaurar-responder.sh  (Kali) -- vuelve a activar los servidores SMB y HTTP de Responder.
sudo sed -i 's/^SMB = Off/SMB = On/; s/^HTTP = Off/HTTP = On/' /etc/responder/Responder.conf
grep -E '^(SMB|HTTP) =' /etc/responder/Responder.conf
