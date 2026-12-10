#!/usr/bin/env bash
set -euo pipefail
if [[ "${EUID}" -ne 0 ]]; then echo "Lance ce script avec sudo : sudo bash install.sh" >&2; exit 1; fi
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
for file in "${SCRIPT_DIR}/site/index.html" "${SCRIPT_DIR}/site/styles.css" "${SCRIPT_DIR}/site/app.js" "${SCRIPT_DIR}/nginx/linux-pratique.conf"; do
  if [[ ! -f "${file}" ]]; then echo "Fichier manquant : ${file}" >&2; exit 1; fi
done
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y nginx
install -d -o root -g root -m 0755 /var/www/linux-pratique
install -o root -g root -m 0644 "${SCRIPT_DIR}/site/index.html" /var/www/linux-pratique/index.html
install -o root -g root -m 0644 "${SCRIPT_DIR}/site/styles.css" /var/www/linux-pratique/styles.css
install -o root -g root -m 0644 "${SCRIPT_DIR}/site/app.js" /var/www/linux-pratique/app.js
install -o root -g root -m 0644 "${SCRIPT_DIR}/nginx/linux-pratique.conf" /etc/nginx/sites-available/linux-pratique
ln -sfn /etc/nginx/sites-available/linux-pratique /etc/nginx/sites-enabled/linux-pratique
nginx -t
systemctl enable --now nginx
systemctl reload nginx
echo "Installation terminée : Nginx écoute sur le port 8080."
echo "Ouvre http://ADRESSE_DE_LA_VM:8080 depuis le réseau du collège."