variable "name_prefix" {
  description = "Préfixe de nommage <projet>-<environnement>."
  type        = string

  validation {
    condition     = length(var.name_prefix) <= 28
    error_message = "name_prefix est limité à 28 caractères (noms ALB et Target Group : 32 maximum)."
  }
}

variable "vpc_id" {
  description = "VPC du Target Group."
  type        = string
}

variable "public_subnet_ids" {
  description = "Sous-réseaux publics de l'ALB (au moins deux zones)."
  type        = list(string)

  validation {
    condition     = length(var.public_subnet_ids) >= 2
    error_message = "Un ALB nécessite au moins deux sous-réseaux."
  }
}

variable "security_group_id" {
  description = "Security Group de l'ALB."
  type        = string
}

variable "app_port" {
  description = "Port HTTP des instances."
  type        = number
  default     = 80
}

variable "health_check_path" {
  description = "Chemin utilisé par le health check."
  type        = string
  default     = "/health"

  validation {
    condition     = startswith(var.health_check_path, "/")
    error_message = "health_check_path doit commencer par /."
  }
}

variable "certificate_arn" {
  description = "ARN d'un certificat ACM. Vide : HTTP seul. Renseigné : HTTPS et redirection HTTP."
  type        = string
  default     = ""
}

variable "access_logs_bucket" {
  description = "Bucket S3 recevant les journaux d'accès."
  type        = string
}

variable "access_logs_prefix" {
  description = "Préfixe des journaux d'accès."
  type        = string
}

variable "deletion_protection" {
  description = "Protège l'ALB contre la suppression."
  type        = bool
  default     = false
}
