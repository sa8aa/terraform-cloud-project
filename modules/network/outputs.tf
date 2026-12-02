output "vpc_id" {
  description = "Identifiant du VPC."
  value       = aws_vpc.this.id
}

output "public_subnet_ids" {
  description = "Sous-réseaux publics (ALB, NAT)."
  value       = [for k in local.az_keys : aws_subnet.public[k].id]

  # Les consommateurs attendent que le routage Internet soit en place.
  depends_on = [aws_route.public_internet, aws_route_table_association.public]
}

output "app_subnet_ids" {
  description = "Sous-réseaux privés applicatifs."
  value       = [for k in local.az_keys : aws_subnet.app[k].id]

  # Sans route vers la NAT, le user_data ne pourrait pas installer nginx.
  depends_on = [aws_route.app_nat, aws_route_table_association.app]
}

output "db_subnet_ids" {
  description = "Sous-réseaux privés dédiés à la base de données."
  value       = [for k in local.az_keys : aws_subnet.db[k].id]
}
