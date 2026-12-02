# Plan et résultats des tests

Compléter les colonnes **Résultat obtenu** et **Preuve** après exécution. Aucun de ces tests n'a encore été exécuté sur AWS.

| # | Test | Procédure | Résultat attendu | Résultat obtenu | Preuve |
|---|---|---|---|---|---|
| 1 | Format | `terraform fmt -check -recursive` | Aucune différence | à exécuter | |
| 2 | Validation | `scripts/check.sh` | Success | à exécuter | |
| 3 | Plan | `scripts/tf.sh dev plan` | Plan sans erreur | à exécuter | |
| 4 | Accès Web | ouvrir `app_url` | Page disponible | à exécuter | |
| 5 | Répartition | `scripts/test-web.sh dev` | Au moins deux hôtes | à exécuter | |
| 6 | Panne | `scripts/test-failover.sh dev` | Service disponible, instance remplacée | à exécuter | |
| 7 | Auto Scaling | `scripts/test-scaling.sh dev` | 2 → 3 → 2 instances | à exécuter | |
| 8 | Sécurité DB | `scripts/test-db.sh dev` | Refus depuis Internet, `OPEN` depuis l'instance | à exécuter | |
| 9 | Destruction | `scripts/tf.sh dev destroy` puis `scripts/verify-destroy.sh dev` | Ressources supprimées | à exécuter | |

Garder les journaux :

```bash
mkdir -p evidence
scripts/test-web.sh dev 2>&1 | tee evidence/05-repartition.log
```

Remarques :

- Test 6 : quelques erreurs sont possibles pendant la détection (jusqu'à environ 30 s) ; le script tolère 5 %.
- Test 7 : la politique de suivi de cible peut ensuite réduire la capacité d'elle-même.
