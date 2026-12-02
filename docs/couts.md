# Estimation des coûts

Base : région eu-west-1, 730 heures par mois, prix à la demande en USD, hors taxes et hors offres gratuites. Prix relevés le 2 décembre 2026 sur des sources tierces ; les lignes marquées `*` sont des **hypothèses non vérifiées**. Contrôler avec le [calculateur AWS](https://calculator.aws/) avant déploiement.

| Poste | Prix unitaire (USD) | dev / test (par mois) | prod (par mois) |
|---|---|---|---|
| NAT Gateway | 0,048 / h | 35,04 (1) | 70,08 (2) |
| Application Load Balancer | 0,0252 / h | 18,40 | 18,40 |
| LCU (environ 0,1) | 0,008 / LCU-h | 0,58 | 0,58 |
| IPv4 publiques | 0,005 / h | 10,95 (3) | 14,60 (4) |
| EC2 t3.micro x 2 | 0,0114 / h | 16,64 | 16,64 |
| RDS db.t3.micro MySQL | environ 0,018 / h | 13,14 | 26,28 (Multi-AZ, supposé x2) |
| EBS gp3 16 Gio `*` | 0,088 / Gio-mois | 1,41 | 1,41 |
| Stockage RDS 20 Gio `*` | 0,127 / Gio-mois | 2,54 | 5,08 |
| Secret Secrets Manager `*` | 0,40 | 0,40 | 0,40 |
| Supervision détaillée `*` | 0,30 / métrique | 0 | 4,20 |
| S3, données NAT, divers `*` | forfait | 1,00 | 2,00 |
| **Total** |  | **environ 100** | **environ 160** |

| Scénario | Coût approximatif |
|---|---|
| dev pendant une démonstration de 8 h | 1,10 USD |
| Les trois environnements pendant 24 h | 12 USD |
| Les trois environnements pendant un mois | 360 USD |

Instances supplémentaires lors d'un scale-out : environ 0,0114 USD/h chacune, plus disque et crédits CPU éventuels.

## Ressources génératrices de coûts

NAT Gateway, ALB, IPv4 publiques, instances EC2 et volumes, RDS (instance, stockage, snapshots manuels), Secrets Manager, S3 (y compris les anciennes versions).

## Maîtrise

- Validations Terraform sur les types d'instances et `max_size`.
- Une seule NAT en dev et test.
- Cycle de vie S3.
- `terraform destroy` puis `scripts/verify-destroy.sh <env>`.
- Créer une alerte dans AWS Budgets (par exemple 20 USD).

## Sources des prix

- [NAT Gateway eu-west-1](https://costgoat.com/pricing/aws-nat-gateway)
- [EC2 t3.micro eu-west-1](https://www.doit.com/compute/compute/aws/eu-west-1/t3.micro)
- [ALB et IPv4 publiques](https://clowdey.ai/blog/load-balancer-costs/)
- [RDS db.t3.micro](https://www.bytebase.com/dbcost/rds/instance/db.t3.micro.md) (13 USD/mois, converti en taux horaire)
