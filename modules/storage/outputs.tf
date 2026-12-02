output "bucket_name" {
  description = "Nom du bucket de données."
  value       = local.bucket_id

  depends_on = [aws_s3_bucket.this, terraform_data.cli_bucket]
}

output "bucket_arn" {
  description = "ARN du bucket de données."
  value       = local.bucket_arn
}

output "log_bucket_name" {
  description = "Bucket prêt à recevoir les journaux de l'ALB (politique et chiffrement appliqués)."
  value       = local.bucket_id

  # L'ALB teste l'écriture dès l'activation des journaux.
  depends_on = [
    aws_s3_bucket_policy.this,
    aws_s3_bucket_server_side_encryption_configuration.this,
  ]
}

output "log_prefix" {
  description = "Préfixe des journaux de l'ALB."
  value       = var.log_prefix
}
