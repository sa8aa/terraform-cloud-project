# Architecture

![Schéma](architecture.png)

## Flux

1. L'utilisateur atteint l'ALB (sous-réseaux publics) en HTTP, ou HTTPS si un certificat est fourni.
2. L'ALB répartit les requêtes entre les instances saines des deux zones.
3. Les instances (sous-réseaux privés, sans IP publique) sortent uniquement en HTTPS, via la NAT Gateway ou l'endpoint S3.
4. Seul le Security Group applicatif peut joindre MySQL sur le port 3306.
5. Les sous-réseaux de la base n'ont aucune route vers Internet.

## Plan d'adressage (dev)

| Sous-réseau | CIDR | Zone | Route par défaut |
|---|---|---|---|
| Public A / B | 10.20.1.0/24, 10.20.2.0/24 | A / B | Internet Gateway |
| App A / B | 10.20.11.0/24, 10.20.12.0/24 | A / B | NAT Gateway |
| DB A / B | 10.20.21.0/24, 10.20.22.0/24 | A / B | aucune |

test et prod utilisent 10.30.0.0/16 et 10.40.0.0/16 avec le même découpage.

## Haute disponibilité

| Panne | Comportement attendu |
|---|---|
| Une instance | L'ALB l'écarte après deux health checks en échec ; l'ASG la remplace |
| Une zone | L'autre zone sert le trafic ; l'ASG recrée la capacité. En dev/test, si la zone de la NAT tombe, les nouvelles instances ne peuvent plus s'installer |
| Base de données (prod) | Bascule automatique vers le standby Multi-AZ |
| Base de données (dev/test) | Pas de bascule : restauration depuis sauvegarde |

## Choix techniques

| Choix | Raison |
|---|---|
| Région eu-west-1 | Valeur du tableau des variables du sujet |
| Verrou natif S3 | Évite une table DynamoDB ; demandé dans l'exemple du sujet |
| Un dossier par environnement | État et variables séparés, cible lisible ; les modules restent communs |
| SSM Session Manager | Administration sans SSH ni bastion |
| AMI lue dans SSM | Toujours la dernière Amazon Linux 2023 ; une nouvelle AMI déclenche un remplacement progressif au déploiement suivant |
| MySQL 8.4 | Version LTS ; MySQL 8.0 est sorti du support standard RDS en 2026 |
