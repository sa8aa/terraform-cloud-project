output "address" {
  description = "Nom DNS privé de la base."
  value       = aws_db_instance.this.address
}

output "identifier" {
  description = "Identifiant de l'instance RDS."
  value       = aws_db_instance.this.identifier
}

output "master_secret_arn" {
  description = "ARN du secret Secrets Manager contenant le mot de passe."
  value       = aws_db_instance.this.master_user_secret[0].secret_arn
}
