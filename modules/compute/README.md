# Module `compute`

Launch Template (Amazon Linux 2023, IMDSv2, disque chiffré), user_data nginx, Auto Scaling Group et politique de suivi de cible CPU.

## Exemple

```hcl
module "compute" {
  source                = "../../modules/compute"
  name_prefix           = "cloud5-dev"
  project_name          = "cloud5"
  environment           = "dev"
  tags                  = local.common_tags
  subnet_ids            = module.network.app_subnet_ids
  security_group_id     = module.security.app_security_group_id
  instance_profile_name = module.security.instance_profile_name
  target_group_arn      = module.load_balancer.target_group_arn
}
```

## Entrées

| Nom | Type | Défaut | Description |
|---|---|---|---|
| `name_prefix` | `string` | **requis** | Préfixe de nommage <projet>-<environnement>. |
| `project_name` | `string` | **requis** | Nom du projet affiché sur la page Web. |
| `environment` | `string` | **requis** | Environnement affiché sur la page Web. |
| `tags` | `map(string)` | **requis** | Tags à propager aux instances (default_tags ne le fait pas pour un ASG). |
| `instance_type` | `string` | `"t3.micro"` | Type d'instance EC2 (architecture x86_64). |
| `min_size` | `number` | `2` | Nombre minimal d'instances. |
| `max_size` | `number` | `4` | Nombre maximal d'instances. |
| `desired_capacity` | `number` | `2` | Capacité initiale (ensuite pilotée par l'Auto Scaling). |
| `cpu_target` | `number` | `50` | Utilisation CPU moyenne visée par la politique de scaling (%). |
| `subnet_ids` | `list(string)` | **requis** | Sous-réseaux privés applicatifs. |
| `security_group_id` | `string` | **requis** | Security Group des instances. |
| `instance_profile_name` | `string` | **requis** | Profil d'instance IAM. |
| `target_group_arn` | `string` | **requis** | Target Group de l'ALB. |
| `detailed_monitoring` | `bool` | `false` | Active la supervision EC2 à la minute (payante). |
| `ami_ssm_parameter` | `string` | `"/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"` | Paramètre SSM public donnant la dernière AMI Amazon Linux 2023. |

## Sorties

| Nom | Description |
|---|---|
| `autoscaling_group_name` | Nom de l'Auto Scaling Group. |
| `launch_template_id` | Identifiant du Launch Template. |
