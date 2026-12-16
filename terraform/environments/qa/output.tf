output "secret_arns" {
  description = "QA Secrets Manager ARNs"

  value = module.secrets_manager.secret_arns
}