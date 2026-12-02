# Choix de sécurité

## Règles minimales du sujet

| Exigence | Mise en œuvre | Fichier |
|---|---|---|
| ALB : HTTP/HTTPS depuis Internet | Règles entrantes 80 et 443 sur `sg-alb` (443 n'écoute qu'avec un certificat) | `modules/security`, `modules/load-balancer` |
| Instances : Web depuis l'ALB seulement | Règle entrante référençant `sg-alb` | `modules/security` |
| Base : depuis l'application seulement | Règle entrante 3306 référençant `sg-app`, aucune règle sortante | `modules/security` |
| Aucun secret dans Git | Mot de passe géré par Secrets Manager, OIDC, `.gitignore`, contrôle dans le pipeline | `modules/database`, workflow |
| Accès administratif limité | SSM Session Manager ; port 22 jamais ouvert ; accès tracé par IAM et CloudTrail | `modules/security` |
| S3 sans accès public | Block Public Access, `BucketOwnerEnforced`, TLS obligatoire | `modules/storage`, `bootstrap` |
| Chiffrement | État (SSE-S3), bucket de données (SSE-S3), EBS, RDS ; TLS obligatoire vers MySQL | divers |
| IAM limité | Voir ci-dessous | `bootstrap`, `modules/security` |

## Identités

| Rôle | Qui l'assume | Droits |
|---|---|---|
| `gha-cloud5-plan` | Pull Requests et branche `main` | `ReadOnlyAccess` + écriture du seul fichier de verrou |
| `gha-cloud5-apply-<env>` | Job rattaché à l'environnement GitHub `<env>` | Déploiement ; écrit uniquement son propre état |
| `cloud5-<env>-app-role` | Instances EC2 | `AmazonSSMManagedInstanceCore` + lecture de `assets/*` |

Protection contre l'élévation de privilèges : le pipeline ne peut créer que des rôles `cloud5-<env>-*` portant la limite `cloud5-app-boundary`, n'y attacher que la politique SSM, et ne les transmettre qu'à EC2. Ses propres rôles (`gha-*`) sont hors de ce périmètre.

## Risques résiduels

| Risque | Détail | Amélioration possible |
|---|---|---|
| Rôle apply large sur 4 services | `ec2:*`, `elasticloadbalancing:*`, `autoscaling:*`, `rds:*` limités à la région, pas à l'environnement | Conditions sur les tags (ABAC) ou un compte AWS par environnement |
| Rôle plan en lecture globale | `ReadOnlyAccess` permet de lire de nombreuses données du compte, dont les états | Politique sur mesure ; compte dédié |
| Pull Requests internes | Un membre du dépôt peut modifier le workflow dans sa PR et utiliser le rôle plan | Revue obligatoire des changements de `.github/` (CODEOWNERS) |
| HTTP non chiffré | Pas de certificat sans nom de domaine | Fournir `certificate_arn` |
| Artefacts de plan | Dans un dépôt public, résumés et artefacts sont consultables par des tiers : noms de ressources et configuration visibles | Dépôt privé avec une offre permettant les validations |
| Sortie HTTPS ouverte | Les instances peuvent joindre tout hôte sur 443 | Endpoints VPC privés et dépôt de paquets interne |
