#!/usr/bin/env bash
# Adapte le dépôt à votre compte GitHub et à votre réseau.
# Usage : ./scripts/configurer.sh COMPTE_GITHUB PREFIXE_RESEAU IP_PROXMOX
# Exemple : ./scripts/configurer.sh raad-exemple 192.168.1 192.168.1.50
set -euo pipefail
[ $# -eq 3 ] || { sed -n '2,4p' "$0"; exit 1; }
cd "$(dirname "$0")/.."
compte=${1,,} prefixe=$2 pve=$3
[[ $prefixe =~ ^([0-9]{1,3}\.){2}[0-9]{1,3}$ ]] || { echo "Préfixe attendu : 192.168.1"; exit 1; }

mapfile -t fichiers < <(grep -rlE 'VOTRE_COMPTE|192\.168\.20\.' infra gitops)
sed -i -E "s/192\.168\.20\.5([^0-9]|$)/@PVE@\1/g; s/192\.168\.20\./$prefixe./g; s/@PVE@/$pve/g; s/VOTRE_COMPTE/$compte/g" "${fichiers[@]}"
echo "Fichiers adaptés :"; printf '  %s\n' "${fichiers[@]}"
