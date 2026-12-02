variable "aws_region" {
  description = "Région de déploiement."
  type        = string
  default     = "us-east-1"

  validation {
    condition     = can(regex("^[a-z]{2}-[a-z]+-[0-9]$", var.aws_region))
    error_message = "aws_region doit ressembler à us-east-1."
  }
}

variable "project_name" {
  description = "Préfixe de nommage."
  type        = string
  default     = "cloud5"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,11}$", var.project_name))
    error_message = "project_name : 2 à 12 caractères (minuscules, chiffres, tirets), commençant par une lettre."
  }
}

variable "environment" {
  description = "Nom de l'environnement."
  type        = string

  validation {
    condition     = contains(["dev", "test", "prod"], var.environment)
    error_message = "environment doit valoir dev, test ou prod."
  }
}

variable "owner" {
  description = "Responsable des ressources (tag Owner)."
  type        = string

  validation {
    condition     = length(trimspace(var.owner)) > 0
    error_message = "owner ne peut pas être vide."
  }
}

variable "vpc_cidr" {
  description = "Bloc réseau principal (/16)."
  type        = string
}

variable "single_nat_gateway" {
  description = "Une seule NAT Gateway (true) ou une par zone (false)."
  type        = bool
}

variable "instance_type" {
  description = "Type d'instance applicative."
  type        = string
  default     = "t3.micro"
}

variable "min_size" {
  description = "Nombre minimal d'instances."
  type        = number
  default     = 2
}

variable "max_size" {
  description = "Nombre maximal d'instances."
  type        = number
  default     = 4
}

variable "desired_capacity" {
  description = "Nombre initial d'instances."
  type        = number
  default     = 2
}

variable "detailed_monitoring" {
  description = "Supervision EC2 détaillée."
  type        = bool
  default     = false
}

variable "db_instance_class" {
  description = "Classe RDS."
  type        = string
  default     = "db.t3.micro"
}

variable "db_multi_az" {
  description = "Déploiement RDS Multi-AZ."
  type        = bool
}

variable "db_backup_retention_days" {
  description = "Rétention des sauvegardes RDS (jours)."
  type        = number
}

variable "deletion_protection" {
  description = "Protection contre la suppression de l'ALB et de la base."
  type        = bool
}

variable "skip_final_snapshot" {
  description = "Ne pas créer de snapshot final à la destruction de la base."
  type        = bool
}

variable "force_destroy_bucket" {
  description = "Autoriser la destruction du bucket de données non vide."
  type        = bool
}

variable "log_retention_days" {
  description = "Conservation des journaux de l'ALB (jours)."
  type        = number
  default     = 30
}

variable "certificate_arn" {
  description = "Certificat ACM pour HTTPS (vide = HTTP seul)."
  type        = string
  default     = ""
}

variable "create_iam" {
  description = "Créer le rôle IAM des instances. false dans AWS Academy Learner Lab (iam:CreateRole refusé)."
  type        = bool
  default     = true
}

variable "existing_instance_profile_name" {
  description = "Profil d'instance à réutiliser si create_iam = false (Learner Lab : LabInstanceProfile)."
  type        = string
  default     = null
}

variable "bucket_via_cli" {
  description = "Créer le bucket de données avec AWS CLI (Learner Lab : GetBucketObjectLockConfiguration refusé)."
  type        = bool
  default     = false
}
