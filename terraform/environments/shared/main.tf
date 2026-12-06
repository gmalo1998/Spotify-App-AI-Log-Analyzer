
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

module "ecr" {
  source = "../../modules/ecr"

  repository_names = var.repository_names
}


module "secrets_manager" {
  source = "../../modules/secrets-manager"

  secret_names = var.secret_names
}
