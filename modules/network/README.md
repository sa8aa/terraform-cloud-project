# Module `network`

VPC sur deux zones, sous-réseaux publics, applicatifs et base de données, Internet Gateway, NAT Gateway(s), tables de routage, endpoint S3 et Security Group par défaut fermé.

## Exemple

```hcl
module "network" {
  source             = "../../modules/network"
  name_prefix        = "cloud5-dev"
  vpc_cidr           = "10.20.0.0/16"
  availability_zones = ["eu-west-1a", "eu-west-1b"]
  single_nat_gateway = true
}
```

## Entrées

| Nom | Type | Défaut | Description |
|---|---|---|---|
| `name_prefix` | `string` | **requis** | Préfixe de nommage <projet>-<environnement>. |
| `vpc_cidr` | `string` | **requis** | Bloc CIDR du VPC. Un /16 est attendu : les sous-réseaux /24 en sont déduits. |
| `availability_zones` | `list(string)` | **requis** | Les deux zones de disponibilité utilisées. |
| `single_nat_gateway` | `bool` | `true` | true : une seule NAT Gateway (moins chère). false : une par zone (haute disponibilité). |

## Sorties

| Nom | Description |
|---|---|
| `vpc_id` | Identifiant du VPC. |
| `public_subnet_ids` | Sous-réseaux publics (ALB, NAT). |
| `app_subnet_ids` | Sous-réseaux privés applicatifs. |
| `db_subnet_ids` | Sous-réseaux privés dédiés à la base de données. |
