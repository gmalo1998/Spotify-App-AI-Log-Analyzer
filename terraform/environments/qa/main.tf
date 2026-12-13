resource "aws_s3_bucket" "mys3bucket" {
  bucket = "gmalo-qa-tf-ci-test-2026-ganesh-78921"
  tags = {
    Name        = "qa-terraform-ci-s3testbucket"
    Environment = "qa"
  }
}

######******#############

module "secrets_manager" {
  source = "../../modules/secrets-manager"

  environment = "qa"

  secret_names = var.secret_names
}