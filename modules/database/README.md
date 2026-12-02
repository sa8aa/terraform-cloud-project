# Module `database`

RDS MySQL 8.4 privé et chiffré, DB subnet group, groupe de paramètres (TLS obligatoire), mot de passe géré par Secrets Manager.

## Exemple

```hcl
module "database" {
  source            = "../../modules/database"
  name_prefix       = "cloud5-dev"
  subnet_ids        = module.network.db_subnet_ids
  security_group_id = module.security.db_security_group_id
}
```

## Entrées

| Nom | Type | Défaut | Description |
|---|---|---|---|
| `name_prefix` | `string` | **requis** | Préfixe de nommage <projet>-<environnement>. |
| `subnet_ids` | `list(string)` | **requis** | Sous-réseaux privés dédiés à la base (au moins deux zones). |
| `security_group_id` | `string` | **requis** | Security Group de la base. |
| `engine_version` | `string` | `"8.4"` | Version majeure.mineure de MySQL. |
| `instance_class` | `string` | `"db.t3.micro"` | Classe d'instance RDS. |
| `allocated_storage` | `number` | `20` | Stockage alloué en Gio. |
| `db_name` | `string` | `"appdb"` | Nom de la base initiale. |
| `master_username` | `string` | `"appadmin"` | Utilisateur principal. Le mot de passe est généré et conservé par Secrets Manager. |
| `port` | `number` | `3306` | Port MySQL. |
| `multi_az` | `bool` | `false` | Réplique synchrone dans une seconde zone. |
| `backup_retention_days` | `number` | `1` | Rétention des sauvegardes automatiques en jours. |
| `deletion_protection` | `bool` | `false` | Protège la base contre la suppression. |
| `skip_final_snapshot` | `bool` | `true` | true : aucune sauvegarde finale à la destruction. |

## Sorties

| Nom | Description |
|---|---|
| `address` | Nom DNS privé de la base. |
| `identifier` | Identifiant de l'instance RDS. |
| `master_secret_arn` | ARN du secret Secrets Manager contenant le mot de passe. |
