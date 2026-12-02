data "aws_region" "current" {}

locals {
  az_keys = ["a", "b"]
  azs     = { for i, k in local.az_keys : k => var.availability_zones[i] }

  # Avec 10.20.0.0/16 on obtient exactement le plan d'adressage du sujet.
  public_subnets = { a = cidrsubnet(var.vpc_cidr, 8, 1), b = cidrsubnet(var.vpc_cidr, 8, 2) }
  app_subnets    = { a = cidrsubnet(var.vpc_cidr, 8, 11), b = cidrsubnet(var.vpc_cidr, 8, 12) }
  db_subnets     = { a = cidrsubnet(var.vpc_cidr, 8, 21), b = cidrsubnet(var.vpc_cidr, 8, 22) }

  nat_keys = var.single_nat_gateway ? toset(["a"]) : toset(local.az_keys)
}

resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = { Name = "${var.name_prefix}-vpc" }
}

# Le Security Group par défaut est vidé : aucune ressource ne doit l'utiliser.
resource "aws_default_security_group" "this" {
  vpc_id = aws_vpc.this.id

  tags = { Name = "${var.name_prefix}-sg-default-closed" }
}

resource "aws_internet_gateway" "this" {
  vpc_id = aws_vpc.this.id

  tags = { Name = "${var.name_prefix}-igw" }
}

resource "aws_subnet" "public" {
  for_each = local.public_subnets

  vpc_id                  = aws_vpc.this.id
  cidr_block              = each.value
  availability_zone       = local.azs[each.key]
  map_public_ip_on_launch = false

  tags = { Name = "${var.name_prefix}-public-${each.key}", Tier = "public" }
}

resource "aws_subnet" "app" {
  for_each = local.app_subnets

  vpc_id            = aws_vpc.this.id
  cidr_block        = each.value
  availability_zone = local.azs[each.key]

  tags = { Name = "${var.name_prefix}-app-${each.key}", Tier = "private-app" }
}

resource "aws_subnet" "db" {
  for_each = local.db_subnets

  vpc_id            = aws_vpc.this.id
  cidr_block        = each.value
  availability_zone = local.azs[each.key]

  tags = { Name = "${var.name_prefix}-db-${each.key}", Tier = "private-db" }
}

# --- Sortie contrôlée des sous-réseaux applicatifs ---------------------------

resource "aws_eip" "nat" {
  for_each = local.nat_keys

  domain = "vpc"

  tags = { Name = "${var.name_prefix}-eip-nat-${each.key}" }

  depends_on = [aws_internet_gateway.this]
}

resource "aws_nat_gateway" "this" {
  for_each = local.nat_keys

  allocation_id = aws_eip.nat[each.key].id
  subnet_id     = aws_subnet.public[each.key].id

  tags = { Name = "${var.name_prefix}-nat-${each.key}" }

  depends_on = [aws_internet_gateway.this]
}

# --- Tables de routage -------------------------------------------------------

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id

  tags = { Name = "${var.name_prefix}-rt-public" }
}

resource "aws_route" "public_internet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.this.id
}

resource "aws_route_table_association" "public" {
  for_each = aws_subnet.public

  subnet_id      = each.value.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table" "app" {
  for_each = local.app_subnets

  vpc_id = aws_vpc.this.id

  tags = { Name = "${var.name_prefix}-rt-app-${each.key}" }
}

resource "aws_route" "app_nat" {
  for_each = local.app_subnets

  route_table_id         = aws_route_table.app[each.key].id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.this[var.single_nat_gateway ? "a" : each.key].id
}

resource "aws_route_table_association" "app" {
  for_each = local.app_subnets

  subnet_id      = aws_subnet.app[each.key].id
  route_table_id = aws_route_table.app[each.key].id
}

# La table des sous-réseaux DB n'a volontairement aucune route vers Internet.
resource "aws_route_table" "db" {
  vpc_id = aws_vpc.this.id

  tags = { Name = "${var.name_prefix}-rt-db" }
}

resource "aws_route_table_association" "db" {
  for_each = aws_subnet.db

  subnet_id      = each.value.id
  route_table_id = aws_route_table.db.id
}

# Endpoint S3 de type Gateway (sans frais) : le trafic S3 ne passe pas par la NAT.
resource "aws_vpc_endpoint" "s3" {
  vpc_id            = aws_vpc.this.id
  service_name      = "com.amazonaws.${data.aws_region.current.name}.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = [for rt in aws_route_table.app : rt.id]

  tags = { Name = "${var.name_prefix}-vpce-s3" }
}
