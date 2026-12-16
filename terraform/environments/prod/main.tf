module "secrets_manager" {
  source = "../../modules/secrets-manager"

  environment = "prod"

  secret_names = var.secret_names
}