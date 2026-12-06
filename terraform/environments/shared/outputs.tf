
output "ecr_repository_urls" {
  value = module.ecr.repository_urls
}


output "secret_arns" {
  description = "Secrets Manager ARNs"

  value = module.secrets_manager.secret_arns
}
