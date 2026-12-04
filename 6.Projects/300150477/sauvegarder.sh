#!/usr/bin/env bash
set -euo pipefail
umask 077

cd "$(dirname "$0")"
mkdir -p sauvegardes

archive="sauvegardes/point-de-reprise-$(date +%Y%m%d-%H%M%S-%N).tar.gz"
temporaire=$(mktemp sauvegardes/.archive.XXXXXX)
trap 'rm -f -- "$temporaire"' EXIT

tar -czf "$temporaire" -C donnees .
tar -tzf "$temporaire" > /dev/null
mv -- "$temporaire" "$archive"

printf 'Sauvegarde réussie : %s\n' "$archive"
tar -tzf "$archive"
