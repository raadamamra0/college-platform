#!/bin/bash
# Restaure la dernière sauvegarde dans un PostgreSQL jetable et la contrôle.
set -euo pipefail
export PATH="$PATH:$(echo /usr/lib/postgresql/*/bin)"
dossier=${DOSSIER:-/sauvegardes}
travail=${TRAVAIL:-/travail}
debut=$(date +%s)

dernier=$(ls -1 "$dossier"/college-*.dump | tail -n 1)
(cd "$dossier" && sha256sum --check --quiet "$(basename "$dernier").sha256")

export PGHOST="$travail" PGUSER=verif PGDATABASE=verif PGDATA="$travail/donnees"
initdb --username=verif --auth=trust > /dev/null
pg_ctl start --wait --silent --log="$travail/journal" \
  --options="-c listen_addresses='' -k $travail"
trap 'pg_ctl stop --mode=immediate --silent' EXIT
createdb verif
pg_restore --no-owner --exit-on-error --dbname=verif "$dernier"

eleves=$(psql -Atc 'SELECT count(*) FROM eleves')
notes=$(psql -Atc 'SELECT count(*) FROM notes')
echo "Archive testée : $(basename "$dernier")"
echo "Élèves : $eleves, notes : $notes, durée : $(($(date +%s) - debut)) s"
test "$eleves" -gt 0 && test "$notes" -gt 0
echo "Restauration vérifiée"
