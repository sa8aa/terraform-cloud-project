# Valeurs NON sensibles de l'environnement test. Aucun secret ici.
aws_region   = "us-east-1"
project_name = "cloud5"
environment  = "test"
owner        = "equipe-cloud5"

vpc_cidr           = "10.30.0.0/16"
single_nat_gateway = true

instance_type       = "t3.micro"
min_size            = 2
max_size            = 4
desired_capacity    = 2
detailed_monitoring = false

db_instance_class        = "db.t3.micro"
db_multi_az              = false
db_backup_retention_days = 1

deletion_protection  = false
skip_final_snapshot  = true
force_destroy_bucket = true
log_retention_days   = 14

# AWS Academy Learner Lab : pas de création de rôle IAM, on réutilise le profil du labo.
# Compte AWS classique : create_iam = true et supprimer la ligne suivante.
create_iam                     = false
existing_instance_profile_name = "LabInstanceProfile"

# Learner Lab : le bucket est créé par script (voir modules/storage/main.tf).
bucket_via_cli = true
