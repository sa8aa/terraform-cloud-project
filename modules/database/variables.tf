variable "name_prefix" {
  description = "Préfixe de nommage <projet>-<environnement>."
  type        = string
}

variable "subnet_ids" {
  description = "Sous-réseaux privés dédiés à la base (au moins deux zones)."
  type        = list(string)

  validation {
    condition     = length(var.subnet_ids) >= 2
    error_message = "Un DB subnet group nécessite au moins deux zones."
  }
}

variable "security_group_id" {
  description = "Security Group de la base."
  type        = string
}

variable "engine_version" {
  description = "Version majeure.mineure de MySQL."
  type        = string
  default     = "8.4"

  validation {
    condition     = startswith(var.engine_version, "8.4")
    error_message = "Le groupe de paramètres cible MySQL 8.4."
  }
}

variable "instance_class" {
  description = "Classe d'instance RDS."
  type        = string
  default     = "db.t3.micro"

  validation {
    condition     = can(regex("^db\\.t(3|4g)\\.(micro|small|medium)$", var.instance_class))
    error_message = "Pour maîtriser les coûts : db.t3 ou db.t4g en micro, small ou medium."
  }
}

variable "allocated_storage" {
  description = "Stockage alloué en Gio."
  type        = number
  default     = 20

  validation {
    condition     = var.allocated_storage >= 20 && var.allocated_storage <= 100
    error_message = "allocated_storage doit être compris entre 20 et 100 Gio."
  }
}

variable "db_name" {
  description = "Nom de la base initiale."
  type        = string
  default     = "appdb"
}

variable "master_username" {
  description = "Utilisateur principal. Le mot de passe est généré et conservé par Secrets Manager."
  type        = string
  default     = "appadmin"
}

variable "port" {
  description = "Port MySQL."
  type        = number
  default     = 3306
}

variable "multi_az" {
  description = "Réplique synchrone dans une seconde zone."
  type        = bool
  default     = false
}

variable "backup_retention_days" {
  description = "Rétention des sauvegardes automatiques en jours."
  type        = number
  default     = 1

  validation {
    condition     = var.backup_retention_days >= 0 && var.backup_retention_days <= 35
    error_message = "backup_retention_days doit être compris entre 0 et 35."
  }
}

variable "deletion_protection" {
  description = "Protège la base contre la suppression."
  type        = bool
  default     = false
}

variable "skip_final_snapshot" {
  description = "true : aucune sauvegarde finale à la destruction."
  type        = bool
  default     = true
}
