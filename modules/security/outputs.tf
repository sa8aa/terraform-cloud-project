output "alb_security_group_id" {
  description = "Security Group de l'ALB."
  value       = aws_security_group.alb.id

  depends_on = [
    aws_vpc_security_group_ingress_rule.alb_web,
    aws_vpc_security_group_egress_rule.alb_to_app,
  ]
}

output "app_security_group_id" {
  description = "Security Group des instances applicatives."
  value       = aws_security_group.app.id

  depends_on = [
    aws_vpc_security_group_ingress_rule.app_from_alb,
    aws_vpc_security_group_egress_rule.app_https,
    aws_vpc_security_group_egress_rule.app_to_db,
  ]
}

output "db_security_group_id" {
  description = "Security Group de la base de données."
  value       = aws_security_group.db.id

  depends_on = [aws_vpc_security_group_ingress_rule.db_from_app]
}

output "instance_profile_name" {
  description = "Profil d'instance à attacher au Launch Template."
  value       = var.create_iam ? aws_iam_instance_profile.app[0].name : var.existing_instance_profile_name

  depends_on = [aws_iam_role_policy_attachment.ssm, aws_iam_role_policy.app_s3]
}
