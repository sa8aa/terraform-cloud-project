# Plateforme Cloud avec Terraform et CI/CD

Déploiement automatisé d'une application Web hautement disponible sur AWS : VPC sur deux zones, Application Load Balancer, Auto Scaling Group, RDS MySQL privé, S3, IAM au moindre privilège, état Terraform distant et pipeline GitHub Actions pour les environnements **dev**, **test** et **prod**.

![Architecture](docs/architecture.png)

> **État du livrable.** Le code est complet mais n'a pas encore été exécuté contre un compte AWS : `terraform fmt`, `validate`, `plan`, `apply` et les tests restent à lancer et à documenter (voir [docs/tests.md](docs/tests.md)).

## 1. Prérequis

| Outil | Version |
|---|---|
| Terraform | 1.11 ou plus (le pipeline utilise 1.17.2) |
| AWS CLI | v2 |
| Git, Bash 4+, curl | pour les scripts |
| Compte AWS | avec droits d'administration pour le bootstrap |
| Compte GitHub | dépôt **public** recommandé (voir CI/CD) |

Terraform 1.11 est nécessaire car le backend utilise le verrouillage natif S3 (`use_lockfile`). Le minimum `>= 1.6.0` donné en exemple dans le sujet ne suffit pas pour cette option.

## 2. Authentification sans secret en clair

- **Poste local :** `aws configure sso` puis `aws sso login --profile <profil>` et `export AWS_PROFILE=<profil>`. Les identifiants sont temporaires et restent hors du dépôt.
- **Pipeline :** identité fédérée OIDC. GitHub échange un jeton contre des identifiants AWS temporaires ; aucune clé n'est stockée.
- **Base de données :** mot de passe généré et conservé par AWS Secrets Manager (`manage_master_user_password`).

## 3. Démarrage

### 3.1 Bootstrap (une fois)

Voir [bootstrap/README.md](bootstrap/README.md).

### 3.2 Premier formatage et verrouillage des fournisseurs

```bash
terraform fmt -recursive
scripts/check.sh
git add environments/*/.terraform.lock.hcl bootstrap/.terraform.lock.hcl
```

### 3.3 init, plan, apply, destroy

Adapter `owner` dans `environments/<env>/terraform.tfvars`, puis :

```bash
cd environments/dev
terraform init -backend-config="bucket=<state_bucket_name>"
terraform validate
terraform plan -input=false -out=tfplan
terraform show -no-color tfplan > plan.txt
terraform apply tfplan
terraform output app_url
```

Destruction :

```bash
terraform plan -destroy -out=tfplan
terraform apply tfplan
```

Raccourci équivalent : `TF_STATE_BUCKET=<bucket> scripts/tf.sh dev plan|apply|destroy`.

**Détruire prod** demande une étape préalable, car il est protégé : dans `environments/prod/terraform.tfvars`, passer `deletion_protection = false` et `force_destroy_bucket = true`, appliquer, puis détruire. Le snapshot final `cloud5-prod-db-final` est conservé (et facturé) : le supprimer à la main, ainsi qu'avant une nouvelle destruction.

## 4. Organisation

```text
.github/workflows/terraform.yml   Pipeline CI/CD
bootstrap/                        Backend d'état, OIDC, rôles IAM
modules/                          network, security, load-balancer, compute, database, storage
environments/{dev,test,prod}/     Appel des modules, variables et état propres
scripts/                          Déploiement et tests
docs/                             Architecture, sécurité, coûts, tests, mise en route GitHub
```

## 5. Modules

| Module | Contenu |
|---|---|
| [network](modules/network/README.md) | VPC, 6 sous-réseaux, IGW, NAT, routes, endpoint S3 |
| [security](modules/security/README.md) | Security Groups, rôle et profil d'instance |
| [load-balancer](modules/load-balancer/README.md) | ALB, listeners, Target Group, health checks |
| [compute](modules/compute/README.md) | Launch Template, user_data, Auto Scaling Group, politique CPU |
| [database](modules/database/README.md) | RDS MySQL 8.4, subnet group, paramètres |
| [storage](modules/storage/README.md) | S3 chiffré, versionné, cycle de vie |

## 6. Environnements

| Paramètre | dev | test | prod |
|---|---|---|---|
| VPC | 10.20.0.0/16 | 10.30.0.0/16 | 10.40.0.0/16 |
| NAT Gateway | 1 | 1 | 2 |
| Instances (min / max) | 2 / 3 | 2 / 4 | 2 / 4 |
| RDS Multi-AZ | non | non | oui |
| Sauvegardes RDS | 1 jour | 1 jour | 7 jours |
| Protection suppression | non | non | oui |
| Journaux ALB | 7 jours | 14 jours | 90 jours |
| Clé d'état | `dev/terraform.tfstate` | `test/...` | `prod/...` |
| Déploiement | automatique sur `main` | manuel | manuel |

## 7. Variables et sorties principales

| Variable | Exemple | Description |
|---|---|---|
| `aws_region` | eu-west-1 | Région (changer aussi `backend.tf`, `bootstrap` et la variable GitHub) |
| `project_name` | cloud5 | Préfixe de nommage |
| `environment` | dev | dev, test ou prod |
| `owner` | equipe-cloud5 | Tag Owner |
| `vpc_cidr` | 10.20.0.0/16 | Bloc réseau |
| `instance_type` | t3.micro | Type d'instance |
| `min_size` / `max_size` | 2 / 4 | Bornes de l'Auto Scaling |
| `db_instance_class` | db.t3.micro | Classe RDS |
| `certificate_arn` | (vide) | Active HTTPS |

| Sortie | Description |
|---|---|
| `app_url` | URL de l'application |
| `autoscaling_group_name` | Nom de l'ASG |
| `target_group_arn` | Target Group |
| `db_address`, `db_identifier`, `db_secret_arn` | Base de données |
| `data_bucket_name` | Bucket de données |

## 8. CI/CD

| Événement | Effet |
|---|---|
| Pull Request vers `main` | qualité, puis plan de dev, test et prod (publié dans le résumé et en artefact) |
| Push sur `main` (code Terraform) | plan puis apply de **dev** |
| Lancement manuel (`workflow_dispatch`) | plan, apply ou destroy de l'environnement choisi ; apply et destroy exigent `main` et la ressaisie du nom |

Configuration pas à pas : [docs/mise-en-route-github.md](docs/mise-en-route-github.md).

## 9. Tests

```bash
scripts/check.sh               # format et validation
scripts/test-web.sh dev        # accès Web et répartition
scripts/test-failover.sh dev   # panne d'une instance
scripts/test-scaling.sh dev    # Auto Scaling
scripts/test-db.sh dev         # base inaccessible depuis Internet
scripts/verify-destroy.sh dev  # après destruction
```

## 10. Coûts et limites

Ordre de grandeur, si les ressources tournent en continu : environ **100 USD/mois** pour dev ou test et **160 USD/mois** pour prod. Détail : [docs/couts.md](docs/couts.md). **Détruire les environnements après la démonstration.**

Limites connues :

- HTTP seul par défaut : HTTPS exige un nom de domaine et un certificat ACM (`certificate_arn`).
- La page de démonstration n'interroge pas la base ; le flux applicatif → base est vérifié par `scripts/test-db.sh`.
- Une seule NAT Gateway en dev et test : la perte de sa zone coupe la sortie Internet.
- Pas de WAF, de VPC Flow Logs ni d'alarmes de supervision.
- Le rôle apply autorise EC2, ELB, Auto Scaling et RDS sur toute la région (voir [docs/securite.md](docs/securite.md)).

## 11. Dépannage

| Symptôme | Cause probable et solution |
|---|---|
| `terraform fmt -check` échoue | Lancer `terraform fmt -recursive`, valider le résultat |
| `Not authorized to perform sts:AssumeRoleWithWebIdentity` | Le claim `sub` ne correspond pas : vérifier `github_repository` (forme avec `@ID`), le nom de l'environnement GitHub et la branche |
| `AccessDenied` sur le bucket d'état | Identité absente de la politique : l'ajouter à `state_admin_arns` et réappliquer le bootstrap |
| `NoSuchEntity` ou refus sur `cloud5-app-boundary` | Bootstrap non exécuté, ou `project_name` différent |
| `Error acquiring the state lock` | Une autre exécution est en cours ; sinon `terraform force-unlock <ID>` |
| Cibles *unhealthy* | Attendre 3 à 5 minutes ; sinon `aws ssm start-session --target <id>` puis `sudo cat /var/log/cloud-init-output.log` |
| Erreur 502 ou 503 de l'ALB | Aucune cible saine : vérifier NAT, routes et Security Groups |
| Erreur RDS liée à l'offre gratuite (rétention, Multi-AZ, classe) | Réduire `db_backup_retention_days` ou utiliser un compte sans ces restrictions |
| `Saved plan is stale` | L'état a changé depuis le plan : relancer le workflow |
| Suppression refusée en prod | Voir la procédure de destruction (section 3.3) |
