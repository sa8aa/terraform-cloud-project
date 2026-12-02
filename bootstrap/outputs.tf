output "state_bucket_name" {
  description = "Variable GitHub TF_STATE_BUCKET."
  value       = aws_s3_bucket.state.id
}

output "plan_role_arn" {
  description = "Variable GitHub AWS_PLAN_ROLE_ARN (niveau dépôt)."
  value       = aws_iam_role.plan.arn
}

output "apply_role_arns" {
  description = "Variable GitHub AWS_APPLY_ROLE_ARN (une par environnement GitHub)."
  value       = { for k, r in aws_iam_role.apply : k => r.arn }
}
