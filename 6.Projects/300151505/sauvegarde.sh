#!/usr/bin/env bash
# Sauvegarde automatique d'un répertoire avec rotation
# + tableau de bord web (page HTML servie par Nginx)
# Auteur : Arezki Aidene (300151505) - INF1085
set -euo pipefail

SOURCE="${SOURCE:-/home/ubuntu/documents}"
DESTINATION="${DESTINATION:-/var/backups/sauvegarde}"
CONSERVER="${CONSERVER:-7}"
PAGE_WEB="${PAGE_WEB:-/var/www/html/index.html}"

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

NB=$(ls -1 "$DESTINATION"/sauvegarde_*.tar.gz | wc -l)
LIBRE=$(df -h "$DESTINATION" | awk 'NR==2 {print $4}')
echo "Archives présentes : $NB / $CONSERVER"
echo "Espace libre sur $DESTINATION : $LIBRE"

# ------------------------------------------------------------------
# Tableau de bord web
# ------------------------------------------------------------------
generer_page() {
    local fichiers taille_source prochaine machine lignes=""
    machine=$(hostname 2>/dev/null || cat /etc/hostname)
    fichiers=$(find "$SOURCE" -type f | wc -l)
    taille_source=$(du -sh "$SOURCE" | cut -f1)
    prochaine=$( { systemctl list-timers sauvegarde.timer --no-legend 2>/dev/null || true; } \
                | awk '{print $1, $2, $3}' | head -n 1)
    [ -n "$prochaine" ] || prochaine="minuteur inactif"

    while read -r f; do
        lignes+="<tr><td>$(basename "$f")</td><td>$(du -h "$f" | cut -f1)</td>"
        lignes+="<td>$(date -r "$f" '+%Y-%m-%d %H:%M:%S')</td></tr>"
    done < <(ls -1t "$DESTINATION"/sauvegarde_*.tar.gz)

    cat > "$PAGE_WEB.tmp" <<HTML
<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<meta http-equiv="refresh" content="60">
<title>Sauvegardes – $machine</title>
<style>
  body { font-family: system-ui, sans-serif; margin: 2rem auto; max-width: 860px; color: #1f2933; }
  h1 { margin-bottom: .2rem; } .sous { color: #616e7c; margin-top: 0; }
  .cartes { display: grid; grid-template-columns: repeat(4, 1fr); gap: .8rem; margin: 1.5rem 0; }
  .carte { border: 1px solid #d9e2ec; border-radius: 8px; padding: .8rem; }
  .carte b { display: block; font-size: 1.4rem; margin-top: .3rem; }
  table { width: 100%; border-collapse: collapse; }
  th, td { text-align: left; padding: .45rem .6rem; border-bottom: 1px solid #e4e7eb; }
  th { background: #f5f7fa; } .ok { color: #1a7f37; font-weight: 600; }
  footer { margin-top: 1.5rem; color: #7b8794; font-size: .85rem; }
</style>
</head>
<body>
<h1>🗄️ Tableau de bord des sauvegardes</h1>
<p class="sous">Machine <b>$machine</b> – Arezki Aidene (300151505) – INF1085</p>

<p class="ok">✅ Dernière sauvegarde réussie : $(date '+%Y-%m-%d %H:%M:%S')</p>

<div class="cartes">
  <div class="carte">Archives<b>$NB / $CONSERVER</b></div>
  <div class="carte">Source<b>$fichiers fichier(s)</b>$taille_source</div>
  <div class="carte">Espace libre<b>$LIBRE</b></div>
  <div class="carte">Prochaine exécution<b style="font-size:1rem">$prochaine</b></div>
</div>

<table>
  <tr><th>Archive</th><th>Taille</th><th>Date</th></tr>
  $lignes
</table>

<footer>Source : $SOURCE → Destination : $DESTINATION.
Page générée par sauvegarde.sh (minuteur systemd, toutes les heures). Rafraîchie toutes les 60 s.</footer>
</body>
</html>
HTML
    mv "$PAGE_WEB.tmp" "$PAGE_WEB"
    chmod 644 "$PAGE_WEB"
    echo "Tableau de bord mis à jour : $PAGE_WEB"
}

if [ -d "$(dirname "$PAGE_WEB")" ]; then
    generer_page
else
    echo "Nginx absent : $(dirname "$PAGE_WEB") n'existe pas, page web non générée."
fi

echo "=== Sauvegarde terminée ==="
