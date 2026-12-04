#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C

seuil_disque=80
seuil_memoire=85

disque=$(df -P / | awk 'NR == 2 { sub(/%$/, "", $5); print $5 }')
memoire=$(free -m | awk '/^Mem:/ { printf "%.0f", 100 * ($2 - $7) / $2 }')
read -r charge_1min charge_5min charge_15min reste < /proc/loadavg

afficher_utilisation() {
    local nom=$1 valeur=$2 seuil=$3
    local etat='OK'

    if (( valeur >= seuil )); then
        etat='ALERTE'
    fi

    printf '%s : %s %% (seuil %s %%) [%s]\n' "$nom" "$valeur" "$seuil" "$etat"
}

printf '=== Vigie Linux · %s ===\n' "$(hostname)"
printf 'Date : %s\n' "$(date '+%Y-%m-%d %H:%M:%S')"
afficher_utilisation 'Disque /' "$disque" "$seuil_disque"
afficher_utilisation 'Mémoire' "$memoire" "$seuil_memoire"
printf 'Charge moyenne (1, 5, 15 min) : %s / %s / %s\n' \
    "$charge_1min" "$charge_5min" "$charge_15min"
