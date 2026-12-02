# bootstrap-lab

Variante de `bootstrap/` pour **AWS Academy Learner Lab**. Le Lab interdit un appel S3
(`GetBucketObjectLockConfiguration`) que Terraform effectue sur chaque `aws_s3_bucket`, et
interdit OIDC et la création de rôles IAM. Le bucket d'état est donc créé avec AWS CLI :

```bash
bootstrap-lab/create-state-bucket.sh        # région us-east-1, projet cloud5
```
Bucket créé : `tfstate-cloud5-<id du compte>` (versionné, chiffré, privé, TLS obligatoire).
Le dossier `bootstrap/` reste valable pour un compte AWS classique.
