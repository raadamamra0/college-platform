# Plateforme DevOps du collège

Un cluster Kubernetes de trois nœuds sur Proxmox, décrit entièrement par du code.

| Dossier | Contenu | Outil |
| --- | --- | --- |
| `app/` | Portail Flask, tests, image de conteneur | Docker, pytest |
| `infra/terraform/` | Création des trois VM | Terraform |
| `infra/ansible/` | Durcissement, cluster K3s, Argo CD | Ansible |
| `gitops/` | État voulu du cluster | Argo CD, Kustomize |
| `.github/workflows/` | Tests, image, mise en production | GitHub Actions |
| `scripts/` | Configuration, contrôles, mesures | Bash |

## Reconstruire la plateforme

```bash
cd infra/terraform && terraform init && terraform apply
cd ../ansible && ansible-playbook site.yml
```

## Livrer une version

1. Un `git push` sur `main` lance les tests, construit l'image et met à jour la pré-production.
2. Le workflow « Mise en production », lancé à la main, copie cette version en production.
3. Pour revenir en arrière : `git revert` du commit `prod: version …`.

## Exploiter

| Besoin | Commande |
| --- | --- |
| Contrôle général | `./scripts/controles.sh` |
| Mise à jour des nœuds | `ansible-playbook maj.yml` |
| Sauvegarde immédiate | `kubectl -n college-prod create job --from=cronjob/sauvegarde sauvegarde-manuelle` |
| Vérifier une restauration | `kubectl -n college-prod create job --from=cronjob/verification-restauration verif-manuelle` |
| Mesurer une coupure | `./scripts/surveiller.sh` |

Aucun secret n'est écrit en clair : `infra/ansible/secrets.yml` est chiffré par Ansible Vault.
Toutes les données d'élèves sont fictives.
