# Captures à fournir

Enregistrer les images dans ce dossier avec les noms proposés.

| Fichier | Où la prendre |
|---|---|
| `01-pipeline.png` | GitHub → Actions : fmt, validate et plan réussis |
| `02-vpc-subnets.png` | Console AWS → VPC → Resource map |
| `03-alb-target-group.png` | EC2 → Target Groups → cibles *Healthy* |
| `04-asg-instances.png` | EC2 → Auto Scaling Groups → Instance management (deux zones) |
| `05-rds-prive.png` | RDS → base → Connectivity : *Publicly accessible: No*, sous-réseaux DB |
| `06-backend.png` | S3 → bucket d'état : clés par environnement, versioning, chiffrement |
| `07-page-web.png` | Navigateur sur `app_url` (deux hôtes différents) |
| `08-test-panne.png` | Sortie de `scripts/test-failover.sh` |
| `09-destruction.png` | Sortie de `terraform destroy` et de `scripts/verify-destroy.sh` |

Masquer l'identifiant de compte AWS avant diffusion.
