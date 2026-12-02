output "dns_name" {
  description = "Nom DNS public de l'ALB."
  value       = aws_lb.this.dns_name
}

output "url" {
  description = "URL de l'application."
  value       = "${local.https_enabled ? "https" : "http"}://${aws_lb.this.dns_name}"
}

output "target_group_arn" {
  description = "Target Group à rattacher à l'Auto Scaling Group."
  value       = aws_lb_target_group.app.arn

  # Le Target Group doit être relié à un listener avant les health checks.
  depends_on = [aws_lb_listener.http, aws_lb_listener.https]
}
