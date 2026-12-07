# Surveillance de l’espace disque sous Ubuntu

Yanis Nait Idir · 300157374 · INF1085

**État du projet** — Code préparé pour Ubuntu Server sur la VM 104. Le déploiement et les captures des tests restent à faire.

## Objectif

Mesurer le taux d’occupation d’un système de fichiers et signaler le dépassement d’un seuil configurable. Le script lit `df` et écrit le résultat dans le terminal. Il ne requiert aucun privilège administrateur.

## Script

Enregistrer le bloc suivant sous `disk-monitor.sh`.

```bash
#!/usr/bin/env bash
set -euo pipefail

threshold=${1:-80}
mount_point=${2:-/}
if [[ ! $threshold =~ ^([1-9][0-9]?|100)$ ]] || (( $# > 2 )); then
    printf 'Usage: %s [seuil 1-100] [point de montage]\n' "$0" >&2
    exit 2
fi

if ! report=$(LC_ALL=C df -P -- "$mount_point"); then
    exit 2
fi
usage=$(awk 'NR == 2 { sub(/%$/, "", $5); print $5 }' <<< "$report")
if [[ ! $usage =~ ^[0-9]+$ ]]; then
    printf 'Impossible de lire le taux d’utilisation du disque.\n' >&2
    exit 2
fi

if (( usage >= threshold )); then
    printf 'ALERTE | %s | %s%% utilisé | seuil %s%%\n' "$mount_point" "$usage" "$threshold"
    exit 1
fi

printf 'OK | %s | %s%% utilisé | seuil %s%%\n' "$mount_point" "$usage" "$threshold"
```

## Vérification prévue sur la VM

- `bash -n disk-monitor.sh` vérifie la syntaxe.
- `bash disk-monitor.sh 80 /` relève l’occupation de la racine.
- `bash disk-monitor.sh 1 /` permet de vérifier l’alerte si l’occupation est d’au moins 1 %.
- `bash disk-monitor.sh 0 /` permet de vérifier le rejet d’un seuil invalide.

Les codes de sortie sont `0` sous le seuil, `1` à partir du seuil et `2` en cas d’erreur. La capture de validation doit montrer le nom de la VM, la commande et son résultat réel.
