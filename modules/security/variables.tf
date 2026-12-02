variable "name_prefix" {
  description = "Préfixe de nommage <projet>-<environnement>."
  type        = string
}

variable "vpc_id" {
  description = "VPC dans lequel créer les Security Groups."
  type        = string
}

variable "app_port" {
  description = "Port HTTP écouté par les instances applicatives."
  type        = number
  default     = 80

  validation {
    condition     = var.app_port > 0 && var.app_port < 65536
    error_message = "app_port doit être un port TCP valide."
  }
}

variable "db_port" {
  description = "Port de la base de données."
  type        = number
  default     = 3306

  validation {
    condition     = var.db_port > 1023 && var.db_port < 65536
    error_message = "db_port doit être compris entre 1024 et 65535."
  }
}

variable "assets_bucket_arn" {
  description = "ARN du bucket dont les instances peuvent lire le préfixe assets/."
  type        = string
}

variable "permissions_boundary_arn" {
  description = "Limite de permissions (créée par le bootstrap) imposée au rôle des instances."
  type        = string
  default     = null
}

variable "create_iam" {
  description = "Créer le rôle IAM des instances. false dans AWS Academy Learner Lab (iam:CreateRole refusé)."
  type        = bool
  default     = true
}

variable "existing_instance_profile_name" {
  description = "Profil d'instance existant à utiliser si create_iam = false (Learner Lab : LabInstanceProfile)."
  type        = string
  default     = null

  validation {
    condition     = var.create_iam || var.existing_instance_profile_name != null
    error_message = "Renseigner existing_instance_profile_name quand create_iam = false."
  }
}
