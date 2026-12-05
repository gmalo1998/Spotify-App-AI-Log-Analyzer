
resource "aws_ecr_repository" "my_aws_ecr" {
  for_each = var.repository_names

  name                 = each.value
  image_tag_mutability = "IMMUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  encryption_configuration {
    encryption_type = "AES256"
  }

  tags = {
    ManagedBy   = "Terraform"
    Environment = "Shared"
    Project     = "Ecommerce"
  }
}

#####