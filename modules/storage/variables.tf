variable "bucket_name" {
  description = "Nom global unique du bucket de données (ressources et journaux)."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{1,61}[a-z0-9]$", var.bucket_name))
    error_message = "Nom de bucket S3 invalide (3 à 63 caractères : minuscules, chiffres, tirets)."
  }
}

variable "log_prefix" {
  description = "Préfixe des journaux d'accès de l'ALB."
  type        = string
  default     = "alb"
}

variable "log_retention_days" {
  description = "Durée de conservation des journaux de l'ALB, en jours."
  type        = number
  default     = 30

  validation {
    condition     = var.log_retention_days >= 1 && var.log_retention_days <= 365
    error_message = "log_retention_days doit être compris entre 1 et 365."
  }
}

variable "force_destroy" {
  description = "Autorise la destruction d'un bucket non vide (dev et test uniquement)."
  type        = bool
  default     = false
}

variable "create_bucket_with_cli" {
  description = "Créer le bucket avec AWS CLI au lieu de aws_s3_bucket (Learner Lab : GetBucketObjectLockConfiguration refusé)."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags posés sur le bucket quand il est créé avec AWS CLI."
  type        = map(string)
  default     = {}
}
