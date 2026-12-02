# Running the project in AWS Academy Learner Lab

What differs from a normal AWS account, and why:

| Topic | Normal account | Learner Lab | Change in this repo |
|---|---|---|---|
| Region | eu-west-1 | only us-east-1 / us-west-2 | all files use us-east-1 |
| Bootstrap | `bootstrap/` (OIDC, roles, boundary) | iam:CreateRole / OIDC denied | `bootstrap-lab/create-state-bucket.sh` (state bucket only) |
| S3 buckets | `aws_s3_bucket` | SCP denies s3:GetBucketObjectLockConfiguration, which the provider calls | `bucket_via_cli = true`: bucket created/deleted by `modules/storage/bucket.sh`, all settings still managed by Terraform |
| Instance role | dedicated role + boundary | cannot create roles | `create_iam = false`, reuse `LabInstanceProfile` |
| Pipeline login | OIDC role | no OIDC | 3 GitHub secrets, renewed each session |
| ALB access logs, us-east-1 | service principal | same | bucket policy also allows the regional ELB account |

Limitation to state in the defence: in the Lab the servers use the shared `LabInstanceProfile` instead of a dedicated least-privilege role, and the pipeline uses temporary keys instead of federated identity. The code still implements the least-privilege path (`create_iam = true`).

## GitHub configuration
- Repository **secrets**: `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_SESSION_TOKEN` (from *AWS Details > AWS CLI*; renew at each session).
- Repository **variables**: `AWS_REGION = us-east-1`, `TF_STATE_BUCKET = <output of bootstrap-lab>`.
- Environments `dev`, `test`, `prod`; reviewers on `test` and `prod` (public repo needed on the Free plan).
- Warning: a push to `main` touching Terraform files **applies dev automatically** (about 0.14 USD/hour). Merge only when the Lab is running and you are ready to test, then destroy.
