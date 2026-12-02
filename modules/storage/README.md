# Module `storage`

Bucket S3 privé : versioning, chiffrement SSE-S3, TLS obligatoire, cycle de vie, réception des journaux de l'ALB.

## Exemple

```hcl
module "storage" {
  source      = "../../modules/storage"
  bucket_name = "cloud5-dev-data-<compte>"
}
```

## Entrées

| Nom | Type | Défaut | Description |
|---|---|---|---|
| `bucket_name` | `string` | **requis** | Nom global unique du bucket de données (ressources et journaux). |
| `log_prefix` | `string` | `"alb"` | Préfixe des journaux d'accès de l'ALB. |
| `log_retention_days` | `number` | `30` | Durée de conservation des journaux de l'ALB, en jours. |
| `force_destroy` | `bool` | `false` | Autorise la destruction d'un bucket non vide (dev et test uniquement). |

## Sorties

| Nom | Description |
|---|---|
| `bucket_name` | Nom du bucket de données. |
| `bucket_arn` | ARN du bucket de données. |
| `log_bucket_name` | Bucket prêt à recevoir les journaux de l'ALB (politique et chiffrement appliqués). |
| `log_prefix` | Préfixe des journaux de l'ALB. |
