terraform {
  backend "s3" {
    bucket       = "ecomm-three-tier-tfstate-975324005004"
    key          = "prod/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}