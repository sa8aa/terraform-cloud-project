# Valeurs NON sensibles de l'environnement prod. Aucun secret ici.
aws_region   = "us-east-1"
project_name = "cloud5"
environment  = "prod"
owner        = "equipe-cloud5"

vpc_cidr           = "10.40.0.0/16"
single_nat_gateway = false

instance_type       = "t3.micro"
min_size            = 2
max_size            = 4
desired_capacity    = 2
detailed_monitoring = true

db_instance_class        = "db.t3.micro"
db_multi_az              = true
db_backup_retention_days = 7

deletion_protection  = true
skip_final_snapshot  = false
force_destroy_bucket = false
log_retention_days   = 90

# AWS Academy Learner Lab : pas de création de rôle IAM, on réutilise le profil du labo.
# Compte AWS classique : create_iam = true et supprimer la ligne suivante.
create_iam                     = false
existing_instance_profile_name = "LabInstanceProfile"

# Learner Lab : le bucket est créé par script (voir modules/storage/main.tf).
bucket_via_cli = true
