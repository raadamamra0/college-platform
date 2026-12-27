#!/usr/bin/env bash
# Contrôle général de la plateforme. Usage : ./scripts/controles.sh
export KUBECONFIG=${KUBECONFIG:-$HOME/.kube/college.yaml}
erreurs=0
verifier() { # libellé, valeur attendue, valeur obtenue
  if [ "$2" = "$3" ]; then echo "OK      $1 : $3"
  else echo "ERREUR  $1 : attendu $2, obtenu ${3:-rien}"; erreurs=$((erreurs + 1)); fi
}
verifier "Nœuds prêts" 3 "$(kubectl get nodes --no-headers | grep -cw Ready)"
verifier "Applications Argo CD synchronisées et saines" 7 \
  "$(kubectl -n argocd get applications --no-headers | grep -c 'Synced *Healthy')"
verifier "Répliques du portail" 3 \
  "$(kubectl -n college-prod get deploy college-app -o jsonpath='{.status.readyReplicas}')"
verifier "Nœuds portant une réplique" 3 \
  "$(kubectl -n college-prod get pods -l app=college-app -o jsonpath='{range .items[*]}{.spec.nodeName}{"\n"}{end}' | sort -u | wc -l)"
verifier "Instances PostgreSQL" 3 \
  "$(kubectl -n college-prod get cluster college-db -o jsonpath='{.status.readyInstances}')"
verifier "Portail en HTTPS" 200 "$(curl -sk -m 5 -o /dev/null -w '%{http_code}' https://college.lan/readyz)"
verifier "Pré-production en HTTPS" 200 "$(curl -sk -m 5 -o /dev/null -w '%{http_code}' https://staging.college.lan/readyz)"
exit "$erreurs"
