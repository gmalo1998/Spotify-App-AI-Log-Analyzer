
resource "aws_secretsmanager_secret" "this" {
  for_each = var.secret_names

  name        = each.value
  description = "Application secrets managed by Terraform"

  recovery_window_in_days = 7

  tags = {
    ManagedBy   = "Terraform"
    Environment = var.environment
    Project     = "Spotify"
  }
}
