data "aws_caller_identity" "current" {}

data "aws_region" "current" {}

# us-east-1 et les régions anciennes livrent les journaux via un compte ELB régional.
data "aws_elb_service_account" "main" {}

locals {
  bucket_id  = var.bucket_name
  bucket_arn = "arn:aws:s3:::${var.bucket_name}"
}

# Mode normal : le bucket est créé par le fournisseur AWS.
resource "aws_s3_bucket" "this" {
  count = var.create_bucket_with_cli ? 0 : 1

  bucket        = var.bucket_name
  force_destroy = var.force_destroy

  tags = { Name = var.bucket_name }
}

# Mode Learner Lab : la politique du Lab interdit s3:GetBucketObjectLockConfiguration, appelé par
# la ressource aws_s3_bucket après chaque création ou lecture. Le bucket est donc créé (et supprimé
# à la destruction) par un script ; tous les réglages restent gérés par Terraform ci-dessous.
resource "terraform_data" "cli_bucket" {
  count = var.create_bucket_with_cli ? 1 : 0

  input = {
    name   = var.bucket_name
    region = data.aws_region.current.name
    script = "${path.module}/bucket.sh"
    force  = tostring(var.force_destroy)
  }

  provisioner "local-exec" {
    command = "bash ${self.input.script} create ${self.input.name} ${self.input.region}"

    environment = {
      TAGGING = jsonencode({ TagSet = [for k, v in merge(var.tags, { Name = var.bucket_name }) : { Key = k, Value = v }] })
    }
  }

  provisioner "local-exec" {
    when    = destroy
    command = "bash ${self.input.script} delete ${self.input.name} ${self.input.region} ${self.input.force}"
  }
}

resource "aws_s3_bucket_public_access_block" "this" {
  bucket = local.bucket_id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true

  depends_on = [aws_s3_bucket.this, terraform_data.cli_bucket]
}

resource "aws_s3_bucket_ownership_controls" "this" {
  bucket = local.bucket_id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }

  depends_on = [aws_s3_bucket.this, terraform_data.cli_bucket]
}

resource "aws_s3_bucket_versioning" "this" {
  bucket = local.bucket_id

  versioning_configuration {
    status = "Enabled"
  }

  depends_on = [aws_s3_bucket.this, terraform_data.cli_bucket]
}

# Les journaux d'accès d'un ALB n'acceptent que le chiffrement SSE-S3 (AES256).
resource "aws_s3_bucket_server_side_encryption_configuration" "this" {
  bucket = local.bucket_id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }

  depends_on = [aws_s3_bucket.this, terraform_data.cli_bucket]
}

resource "aws_s3_bucket_lifecycle_configuration" "this" {
  bucket = local.bucket_id

  rule {
    id     = "expire-alb-logs"
    status = "Enabled"

    filter {
      prefix = "${var.log_prefix}/"
    }

    expiration {
      days = var.log_retention_days
    }
  }

  rule {
    id     = "cleanup-old-versions"
    status = "Enabled"

    filter {
      prefix = ""
    }

    noncurrent_version_expiration {
      noncurrent_days = 30
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }

  depends_on = [aws_s3_bucket_versioning.this]
}

data "aws_iam_policy_document" "this" {
  statement {
    sid     = "DenyInsecureTransport"
    effect  = "Deny"
    actions = ["s3:*"]
    resources = [
      local.bucket_arn,
      "${local.bucket_arn}/*",
    ]

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }

  statement {
    sid       = "AllowAlbLogDelivery"
    effect    = "Allow"
    actions   = ["s3:PutObject"]
    resources = ["${local.bucket_arn}/${var.log_prefix}/AWSLogs/${data.aws_caller_identity.current.account_id}/*"]

    principals {
      type        = "Service"
      identifiers = ["logdelivery.elasticloadbalancing.amazonaws.com"]
    }

    principals {
      type        = "AWS"
      identifiers = [data.aws_elb_service_account.main.arn]
    }
  }
}

resource "aws_s3_bucket_policy" "this" {
  bucket = local.bucket_id
  policy = data.aws_iam_policy_document.this.json

  depends_on = [aws_s3_bucket_public_access_block.this]
}

# Ressource statique de démonstration, lisible par les instances via leur rôle IAM.
resource "aws_s3_object" "readme" {
  bucket       = local.bucket_id
  key          = "assets/info.txt"
  content      = "Ressources de l'application - gerees par Terraform.\n"
  content_type = "text/plain"

  depends_on = [aws_s3_bucket_server_side_encryption_configuration.this]
}
