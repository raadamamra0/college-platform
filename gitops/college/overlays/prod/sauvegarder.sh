#!/bin/bash
# Exporte la base, écrit une empreinte et conserve 14 jours d'archives.
set -euo pipefail
export PATH="$PATH:$(echo /usr/lib/postgresql/*/bin)"
dossier=${DOSSIER:-/sauvegardes}
fichier="$dossier/college-$(date +%Y%m%d-%H%M%S).dump"

# Les règles réseau mettent quelques secondes à connaître un nouveau pod :
# on attend que la base réponde, une minute au plus.
for _ in $(seq 1 30); do
  pg_isready --quiet --dbname="$DATABASE_URL" && break
  sleep 2
done

pg_dump --format=custom --no-owner --file="$fichier.partiel" "$DATABASE_URL"
mv "$fichier.partiel" "$fichier"
(cd "$dossier" && sha256sum "$(basename "$fichier")" > "$(basename "$fichier").sha256")
find "$dossier" -name 'college-*' -mtime +14 -delete
echo "Sauvegarde terminée : $(basename "$fichier") ($(stat -c %s "$fichier") octets)"
