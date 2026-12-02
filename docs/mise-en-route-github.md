# Mise en route GitHub

## 1. Dépôt

Créer un dépôt, de préférence **public**. Les *required reviewers* des environnements ne sont proposés, avec les offres Free, Pro et Team, que pour les dépôts publics. Aucun secret ne doit y figurer.

```bash
git init -b main
git add .
git commit -m "Infrastructure Terraform initiale"
git remote add origin git@github.com:<proprietaire>/terraform-cloud-project.git
git push -u origin main
```

Le bootstrap ayant besoin des identifiants du dépôt, créer le dépôt avant de l'exécuter. Le premier push lance le pipeline : il échouera tant que les variables ci-dessous ne sont pas définies.

## 2. Variables (Settings → Secrets and variables → Actions → Variables)

| Variable | Niveau | Valeur |
|---|---|---|
| `AWS_REGION` | dépôt | eu-west-1 |
| `TF_STATE_BUCKET` | dépôt | sortie `state_bucket_name` |
| `AWS_PLAN_ROLE_ARN` | dépôt | sortie `plan_role_arn` |
| `AWS_APPLY_ROLE_ARN` | environnement dev, test, prod | valeur correspondante de `apply_role_arns` |

## 3. Environnements (Settings → Environments)

| Environnement | Required reviewers | Deployment branches |
|---|---|---|
| dev | aucun | `main` |
| test | au moins un | `main` |
| prod | au moins un (idéalement l'autre membre du binôme) | `main` |

La restriction à `main` est indispensable : le rôle AWS fait confiance au nom de l'environnement, c'est GitHub qui contrôle la branche.

## 4. Protection de `main` (Settings → Rules)

- Pull Request obligatoire avec une approbation.
- Vérifications obligatoires : `Qualité (fmt, validate)` et les trois `Plan (...)`.
- Interdire les push forcés.

## 5. Premier cycle

1. Créer une branche, modifier `owner`, ouvrir une Pull Request.
2. Lire les plans dans l'onglet **Summary** de l'exécution.
3. Fusionner : dev est déployé.
4. Actions → Terraform → *Run workflow* : environnement `test`, action `apply`, confirmation `test`. Lire le plan, puis approuver.
