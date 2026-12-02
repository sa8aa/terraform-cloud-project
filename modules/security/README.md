# Module `security`

Security Groups en chaîne (Internet → ALB → application → base) et rôle IAM des instances au moindre privilège.

## Exemple

```hcl
module "security" {
  source                   = "../../modules/security"
  name_prefix              = "cloud5-dev"
  vpc_id                   = module.network.vpc_id
  assets_bucket_arn        = module.storage.bucket_arn
  permissions_boundary_arn = "arn:aws:iam::<compte>:policy/cloud5-app-boundary"
}
```

## Entrées

| Nom | Type | Défaut | Description |
|---|---|---|---|
| `name_prefix` | `string` | **requis** | Préfixe de nommage <projet>-<environnement>. |
| `vpc_id` | `string` | **requis** | VPC dans lequel créer les Security Groups. |
| `app_port` | `number` | `80` | Port HTTP écouté par les instances applicatives. |
| `db_port` | `number` | `3306` | Port de la base de données. |
| `assets_bucket_arn` | `string` | **requis** | ARN du bucket dont les instances peuvent lire le préfixe assets/. |
| `permissions_boundary_arn` | `string` | **requis** | Limite de permissions (créée par le bootstrap) imposée au rôle des instances. |

## Sorties

| Nom | Description |
|---|---|
| `alb_security_group_id` | Security Group de l'ALB. |
| `app_security_group_id` | Security Group des instances applicatives. |
| `db_security_group_id` | Security Group de la base de données. |
| `instance_profile_name` | Profil d'instance à attacher au Launch Template. |
