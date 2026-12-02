# --- Security Groups ---------------------------------------------------------
# Chaîne autorisée : Internet -> ALB -> application -> base de données.

resource "aws_security_group" "alb" {
  name        = "${var.name_prefix}-sg-alb"
  description = "ALB public : HTTP et HTTPS depuis Internet"
  vpc_id      = var.vpc_id

  tags = { Name = "${var.name_prefix}-sg-alb" }
}

resource "aws_security_group" "app" {
  name        = "${var.name_prefix}-sg-app"
  description = "Instances applicatives : trafic Web provenant du seul ALB"
  vpc_id      = var.vpc_id

  tags = { Name = "${var.name_prefix}-sg-app" }
}

resource "aws_security_group" "db" {
  name        = "${var.name_prefix}-sg-db"
  description = "Base de donnees : connexions provenant de la seule application"
  vpc_id      = var.vpc_id

  tags = { Name = "${var.name_prefix}-sg-db" }
}

resource "aws_vpc_security_group_ingress_rule" "alb_web" {
  for_each = { http = 80, https = 443 }

  security_group_id = aws_security_group.alb.id
  description       = "${upper(each.key)} depuis Internet"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = each.value
  to_port           = each.value
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "alb_to_app" {
  security_group_id            = aws_security_group.alb.id
  description                  = "Vers les instances applicatives"
  referenced_security_group_id = aws_security_group.app.id
  from_port                    = var.app_port
  to_port                      = var.app_port
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "app_from_alb" {
  security_group_id            = aws_security_group.app.id
  description                  = "HTTP depuis le Security Group ALB"
  referenced_security_group_id = aws_security_group.alb.id
  from_port                    = var.app_port
  to_port                      = var.app_port
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "app_https" {
  security_group_id = aws_security_group.app.id
  description       = "HTTPS sortant : paquets, SSM, S3"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "app_to_db" {
  security_group_id            = aws_security_group.app.id
  description                  = "Vers la base de donnees"
  referenced_security_group_id = aws_security_group.db.id
  from_port                    = var.db_port
  to_port                      = var.db_port
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "db_from_app" {
  security_group_id            = aws_security_group.db.id
  description                  = "MySQL depuis le Security Group applicatif"
  referenced_security_group_id = aws_security_group.app.id
  from_port                    = var.db_port
  to_port                      = var.db_port
  ip_protocol                  = "tcp"
}

# --- IAM : rôle des instances (moindre privilège) ----------------------------

data "aws_iam_policy_document" "assume_ec2" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "app" {
  count                = var.create_iam ? 1 : 0
  name                 = "${var.name_prefix}-app-role"
  assume_role_policy   = data.aws_iam_policy_document.assume_ec2.json
  permissions_boundary = var.permissions_boundary_arn
}

# Administration par SSM Session Manager : ni SSH, ni port 22, ni clé.
resource "aws_iam_role_policy_attachment" "ssm" {
  count      = var.create_iam ? 1 : 0
  role       = aws_iam_role.app[0].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

data "aws_iam_policy_document" "app_s3" {
  statement {
    sid       = "ReadAssets"
    actions   = ["s3:GetObject"]
    resources = ["${var.assets_bucket_arn}/assets/*"]
  }

  statement {
    sid       = "ListAssets"
    actions   = ["s3:ListBucket"]
    resources = [var.assets_bucket_arn]

    condition {
      test     = "StringLike"
      variable = "s3:prefix"
      values   = ["assets/*"]
    }
  }
}

resource "aws_iam_role_policy" "app_s3" {
  count  = var.create_iam ? 1 : 0
  name   = "read-assets"
  role   = aws_iam_role.app[0].id
  policy = data.aws_iam_policy_document.app_s3.json
}

resource "aws_iam_instance_profile" "app" {
  count = var.create_iam ? 1 : 0
  name  = "${var.name_prefix}-app-profile"
  role  = aws_iam_role.app[0].name
}
