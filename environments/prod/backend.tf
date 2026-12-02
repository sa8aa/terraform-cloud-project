# Le nom du bucket est fourni à l'initialisation :
#   terraform init -backend-config="bucket=<bucket créé par le bootstrap>"
terraform {
  backend "s3" {
    key          = "prod/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
