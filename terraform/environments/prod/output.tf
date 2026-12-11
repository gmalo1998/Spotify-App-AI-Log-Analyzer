output "secret_arns" {
  description = "PROD Secrets Manager ARNs"

  value = module.secrets_manager.secret_arns
}