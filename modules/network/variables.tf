variable "name_prefix" {
  description = "Préfixe de nommage <projet>-<environnement>."
  type        = string
}

variable "vpc_cidr" {
  description = "Bloc CIDR du VPC. Un /16 est attendu : les sous-réseaux /24 en sont déduits."
  type        = string

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0)) && endswith(var.vpc_cidr, "/16")
    error_message = "vpc_cidr doit être un bloc CIDR IPv4 valide en /16."
  }
}

variable "availability_zones" {
  description = "Les deux zones de disponibilité utilisées."
  type        = list(string)

  validation {
    condition     = length(var.availability_zones) == 2 && length(distinct(var.availability_zones)) == 2
    error_message = "Exactement deux zones de disponibilité distinctes sont requises."
  }
}

variable "single_nat_gateway" {
  description = "true : une seule NAT Gateway (moins chère). false : une par zone (haute disponibilité)."
  type        = bool
  default     = true
}
