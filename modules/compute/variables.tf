variable "name_prefix" {
  description = "Préfixe de nommage <projet>-<environnement>."
  type        = string
}

variable "project_name" {
  description = "Nom du projet affiché sur la page Web."
  type        = string
}

variable "environment" {
  description = "Environnement affiché sur la page Web."
  type        = string
}

variable "tags" {
  description = "Tags à propager aux instances (default_tags ne le fait pas pour un ASG)."
  type        = map(string)
}

variable "instance_type" {
  description = "Type d'instance EC2 (architecture x86_64)."
  type        = string
  default     = "t3.micro"

  validation {
    condition     = can(regex("^t3a?\\.(micro|small|medium)$", var.instance_type))
    error_message = "Pour maîtriser les coûts : t3 ou t3a en micro, small ou medium."
  }
}

variable "min_size" {
  description = "Nombre minimal d'instances."
  type        = number
  default     = 2

  validation {
    condition     = var.min_size >= 2
    error_message = "Au moins deux instances sont nécessaires pour la haute disponibilité."
  }
}

variable "max_size" {
  description = "Nombre maximal d'instances."
  type        = number
  default     = 4

  validation {
    condition     = var.max_size <= 6
    error_message = "max_size est plafonné à 6 pour maîtriser les coûts."
  }
}

variable "desired_capacity" {
  description = "Capacité initiale (ensuite pilotée par l'Auto Scaling)."
  type        = number
  default     = 2
}

variable "cpu_target" {
  description = "Utilisation CPU moyenne visée par la politique de scaling (%)."
  type        = number
  default     = 50

  validation {
    condition     = var.cpu_target >= 20 && var.cpu_target <= 80
    error_message = "cpu_target doit être compris entre 20 et 80."
  }
}

variable "subnet_ids" {
  description = "Sous-réseaux privés applicatifs."
  type        = list(string)

  validation {
    condition     = length(var.subnet_ids) >= 2
    error_message = "Les instances doivent être réparties sur au moins deux sous-réseaux."
  }
}

variable "security_group_id" {
  description = "Security Group des instances."
  type        = string
}

variable "instance_profile_name" {
  description = "Profil d'instance IAM."
  type        = string
}

variable "target_group_arn" {
  description = "Target Group de l'ALB."
  type        = string
}

variable "detailed_monitoring" {
  description = "Active la supervision EC2 à la minute (payante)."
  type        = bool
  default     = false
}

variable "ami_ssm_parameter" {
  description = "Paramètre SSM public donnant la dernière AMI Amazon Linux 2023."
  type        = string
  default     = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}
