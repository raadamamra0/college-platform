#!/usr/bin/env bash
# Interroge le portail toutes les 0,5 s et mesure la durée des coupures.
# Usage : ./scripts/surveiller.sh [URL]   (Ctrl+C pour le bilan)
url=${1:-https://college.lan/readyz}
total=0 echecs=0 plus_longue=0 debut_coupure=0
bilan() {
  echo; echo "Requêtes : $total, échecs : $echecs, coupure la plus longue : ${plus_longue} s"
  exit 0
}
trap bilan INT TERM
while true; do
  total=$((total + 1))
  code=$(curl -sk -o /dev/null -m 2 -w '%{http_code}' "$url")
  if [ "$code" = 200 ]; then
    if [ "$debut_coupure" -ne 0 ]; then
      duree=$(($(date +%s) - debut_coupure)); debut_coupure=0
      [ "$duree" -gt "$plus_longue" ] && plus_longue=$duree
      echo "$(date +%T) rétabli après ${duree} s"
    fi
  else
    echecs=$((echecs + 1))
    if [ "$debut_coupure" -eq 0 ]; then debut_coupure=$(date +%s); echo "$(date +%T) échec (code $code)"; fi
  fi
  sleep 0.5
done
