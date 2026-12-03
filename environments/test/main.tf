data "aws_availability_zones" "available" {
  state = "available"

  filter {
    name   = "opt-in-status"
    values = ["opt-in-not-required"]
  }
}

data "aws_caller_identity" "current" {}

locals {
  name_prefix = "${var.project_name}-${var.environment}"

  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
    Owner       = var.owner
  }

  account_id               = data.aws_caller_identity.current.account_id
  data_bucket_name         = "${local.name_prefix}-data-${local.account_id}"
  permissions_boundary_arn = "arn:aws:iam::${local.account_id}:policy/${var.project_name}-app-boundary"
  app_port                 = 81
  db_port                  = 3306
}

module "network" {
  source = "../../modules/network"

  name_prefix        = local.name_prefix
  vpc_cidr           = var.vpc_cidr
  availability_zones = slice(data.aws_availability_zones.available.names, 0, 2)
  single_nat_gateway = var.single_nat_gateway
}

module "storage" {
  source = "../../modules/storage"

  bucket_name        = local.data_bucket_name
  log_retention_days = var.log_retention_days
  force_destroy      = var.force_destroy_bucket

  create_bucket_with_cli = var.bucket_via_cli
  tags                   = local.common_tags
}

module "security" {
  source = "../../modules/security"

  name_prefix              = local.name_prefix
  vpc_id                   = module.network.vpc_id
  app_port                 = local.app_port
  db_port                  = local.db_port
  assets_bucket_arn        = module.storage.bucket_arn
  permissions_boundary_arn = local.permissions_boundary_arn

  create_iam                     = var.create_iam
  existing_instance_profile_name = var.existing_instance_profile_name
}

module "load_balancer" {
  source = "../../modules/load-balancer"

  name_prefix         = local.name_prefix
  vpc_id              = module.network.vpc_id
  public_subnet_ids   = module.network.public_subnet_ids
  security_group_id   = module.security.alb_security_group_id
  app_port            = local.app_port
  certificate_arn     = var.certificate_arn
  access_logs_bucket  = module.storage.log_bucket_name
  access_logs_prefix  = module.storage.log_prefix
  deletion_protection = var.deletion_protection
}

module "compute" {
  source = "../../modules/compute"

  name_prefix           = local.name_prefix
  project_name          = var.project_name
  environment           = var.environment
  tags                  = local.common_tags
  instance_type         = var.instance_type
  min_size              = var.min_size
  max_size              = var.max_size
  desired_capacity      = var.desired_capacity
  detailed_monitoring   = var.detailed_monitoring
  subnet_ids            = module.network.app_subnet_ids
  security_group_id     = module.security.app_security_group_id
  instance_profile_name = module.security.instance_profile_name
  target_group_arn      = module.load_balancer.target_group_arn
}

module "database" {
  source = "../../modules/database"

  name_prefix           = local.name_prefix
  subnet_ids            = module.network.db_subnet_ids
  security_group_id     = module.security.db_security_group_id
  port                  = local.db_port
  instance_class        = var.db_instance_class
  multi_az              = var.db_multi_az
  backup_retention_days = var.db_backup_retention_days
  deletion_protection   = var.deletion_protection
  skip_final_snapshot   = var.skip_final_snapshot
}
