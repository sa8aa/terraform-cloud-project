variable "aws_region" {
  description = "Région du backend et des environnements."
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Préfixe de nommage, identique à celui des environnements."
  type        = string
  default     = "cloud5"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,11}$", var.project_name))
    error_message = "project_name : 2 à 12 caractères (minuscules, chiffres, tirets)."
  }
}

variable "owner" {
  description = "Responsable (tag Owner)."
  type        = string
}

variable "github_repository" {
  description = <<-EOT
    Partie « dépôt » du claim OIDC de GitHub.
    Dépôt créé, renommé ou transféré après le 15/07/2026 : proprietaire@ID/depot@ID.
    Dépôt plus ancien (sans opt-in) : proprietaire/depot.
  EOT
  type        = string

  validation {
    condition     = can(regex("^[^/:*]+/[^/:*]+$", var.github_repository))
    error_message = "Format attendu : proprietaire/depot ou proprietaire@ID/depot@ID, sans joker."
  }
}

variable "create_oidc_provider" {
  description = "false si le fournisseur OIDC GitHub existe déjà dans le compte AWS."
  type        = bool
  default     = true
}

variable "state_admin_arns" {
  description = "ARN supplémentaires (utilisateurs ou rôles) autorisés sur le bucket d'état."
  type        = list(string)
  default     = []
}
