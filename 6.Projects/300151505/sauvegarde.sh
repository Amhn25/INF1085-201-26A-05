#!/usr/bin/env bash
# Sauvegarde automatique d'un répertoire avec rotation
# Auteur : Arezki Aidene (300151505) - INF1085

set -euo pipefail

SOURCE="${SOURCE:-/home/ubuntu/documents}"
DESTINATION="${DESTINATION:-/var/backups/sauvegarde}"
CONSERVER="${CONSERVER:-7}"          # nombre d'archives gardées

DATE="$(date +%Y-%m-%d_%H-%M-%S)"
ARCHIVE="$DESTINATION/sauvegarde_$DATE.tar.gz"

echo "=== Sauvegarde du $(date '+%Y-%m-%d %H:%M:%S') ==="

if [ ! -d "$SOURCE" ]; then
    echo "ERREUR : le répertoire source $SOURCE n'existe pas."
    exit 1
fi

mkdir -p "$DESTINATION"

tar -czf "$ARCHIVE" -C "$(dirname "$SOURCE")" "$(basename "$SOURCE")"
echo "Archive créée : $ARCHIVE ($(du -h "$ARCHIVE" | cut -f1))"

# Rotation : supprimer les archives les plus anciennes au-delà de $CONSERVER
NB=$(ls -1 "$DESTINATION"/sauvegarde_*.tar.gz | wc -l)
if [ "$NB" -gt "$CONSERVER" ]; then
    ls -1t "$DESTINATION"/sauvegarde_*.tar.gz | tail -n +"$((CONSERVER + 1))" | while read -r vieux; do
        rm -f "$vieux"
        echo "Ancienne archive supprimée : $vieux"
    done
fi

echo "Archives présentes : $(ls -1 "$DESTINATION"/sauvegarde_*.tar.gz | wc -l) / $CONSERVER"
echo "Espace libre sur $DESTINATION : $(df -h "$DESTINATION" | awk 'NR==2 {print $4}')"
echo "=== Sauvegarde terminée ==="
