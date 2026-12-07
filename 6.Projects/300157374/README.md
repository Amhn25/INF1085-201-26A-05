# Surveillance de l’espace disque sous Ubuntu

Yanis Nait Idir · 300157374 · INF1085

**État du projet** — Script installé et testé sur Ubuntu Server 24.04.5 LTS dans la VM 104 (`vm-300157374`).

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

## Vérification sur la VM

Le script est installé dans `/home/ubuntu/inf1085`. La syntaxe a été vérifiée avec `bash -n`. Les commandes de test ont été exécutées sous le compte `ubuntu` depuis le terminal de maintenance.

| Seuil | Résultat observé | Code de sortie |
|---|---|---|
| 80 % | `OK`, 49 % utilisé sur `/` | `0` |
| 1 % | `ALERTE`, 49 % utilisé sur `/` | `1` |
| 0 % | Seuil refusé et aide affichée | `2` |

![Résultats du script sur la VM 104](./images/VM104-tests-surveillance.jpg)
