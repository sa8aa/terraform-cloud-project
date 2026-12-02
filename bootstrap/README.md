# Bootstrap

Configuration exécutée **une seule fois, en local, par un administrateur AWS**, avant tout le reste. Elle crée :

| Ressource | Rôle |
|---|---|
| `tfstate-cloud5-<compte>` | Bucket d'état : chiffré, versionné, privé, TLS obligatoire, accès limité par politique |
| Fournisseur OIDC GitHub | Identité fédérée : aucune clé d'accès stockée dans GitHub |
| `gha-cloud5-plan` | Rôle en lecture seule (+ verrou d'état) pour `terraform plan` |
| `gha-cloud5-apply-{dev,test,prod}` | Un rôle de déploiement par environnement GitHub |
| `cloud5-app-boundary` | Limite de permissions imposée aux rôles créés par le pipeline |

## Procédure

```bash
cd bootstrap
cp terraform.tfvars.example terraform.tfvars    # puis adapter
terraform init
terraform apply
terraform output
```

Ensuite, déplacer l'état du bootstrap dans le bucket :

```bash
cp backend.tf.example backend.tf
terraform init -migrate-state -backend-config="bucket=$(terraform output -raw state_bucket_name)"
```

## Points d'attention

- **Claim OIDC.** Les dépôts créés, renommés ou transférés après le 15 juillet 2026 utilisent `repo:proprietaire@ID/depot@ID:...`. Renseigner `github_repository` sous cette forme (`gh api repos/<proprietaire>/<depot> --jq '.owner.id, .id'`).
- **Fournisseur existant.** Un compte AWS n'accepte qu'un fournisseur OIDC GitHub : mettre `create_oidc_provider = false` s'il existe déjà.
- **Accès à l'état.** Seuls le compte root, l'identité qui exécute le bootstrap, les rôles du pipeline et `state_admin_arns` accèdent au bucket. Ajouter le binôme dans `state_admin_arns`.
- **Destruction.** Le bucket a `prevent_destroy`. En fin de projet : détruire d'abord les environnements, rapatrier l'état (`rm backend.tf && terraform init -migrate-state`), retirer `prevent_destroy`, vider toutes les versions du bucket, puis `terraform destroy`.
