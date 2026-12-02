output "environment" {
  description = "Environnement déployé."
  value       = var.environment
}

output "aws_region" {
  description = "Région déployée."
  value       = var.aws_region
}

output "app_url" {
  description = "URL publique de l'application."
  value       = module.load_balancer.url
}

output "target_group_arn" {
  description = "Target Group de l'ALB."
  value       = module.load_balancer.target_group_arn
}

output "autoscaling_group_name" {
  description = "Auto Scaling Group applicatif."
  value       = module.compute.autoscaling_group_name
}

output "db_address" {
  description = "Nom DNS privé de la base."
  value       = module.database.address
}

output "db_identifier" {
  description = "Identifiant RDS."
  value       = module.database.identifier
}

output "db_secret_arn" {
  description = "Secret contenant le mot de passe de la base."
  value       = module.database.master_secret_arn
}

output "data_bucket_name" {
  description = "Bucket de données et de journaux."
  value       = module.storage.bucket_name
}
