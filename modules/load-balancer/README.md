# Module `load-balancer`

Application Load Balancer public, listeners HTTP et HTTPS (optionnel), Target Group et health checks, journaux d'accès vers S3.

## Exemple

```hcl
module "load_balancer" {
  source             = "../../modules/load-balancer"
  name_prefix        = "cloud5-dev"
  vpc_id             = module.network.vpc_id
  public_subnet_ids  = module.network.public_subnet_ids
  security_group_id  = module.security.alb_security_group_id
  access_logs_bucket = module.storage.log_bucket_name
  access_logs_prefix = module.storage.log_prefix
}
```

## Entrées

| Nom | Type | Défaut | Description |
|---|---|---|---|
| `name_prefix` | `string` | **requis** | Préfixe de nommage <projet>-<environnement>. |
| `vpc_id` | `string` | **requis** | VPC du Target Group. |
| `public_subnet_ids` | `list(string)` | **requis** | Sous-réseaux publics de l'ALB (au moins deux zones). |
| `security_group_id` | `string` | **requis** | Security Group de l'ALB. |
| `app_port` | `number` | `80` | Port HTTP des instances. |
| `health_check_path` | `string` | `"/health"` | Chemin utilisé par le health check. |
| `certificate_arn` | `string` | `""` | ARN d'un certificat ACM. Vide : HTTP seul. Renseigné : HTTPS et redirection HTTP. |
| `access_logs_bucket` | `string` | **requis** | Bucket S3 recevant les journaux d'accès. |
| `access_logs_prefix` | `string` | **requis** | Préfixe des journaux d'accès. |
| `deletion_protection` | `bool` | `false` | Protège l'ALB contre la suppression. |

## Sorties

| Nom | Description |
|---|---|
| `dns_name` | Nom DNS public de l'ALB. |
| `url` | URL de l'application. |
| `target_group_arn` | Target Group à rattacher à l'Auto Scaling Group. |
