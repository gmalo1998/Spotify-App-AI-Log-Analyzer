
variable "repository_names" {
  description = "Shared ECR repositories"
  type        = set(string)
}


variable "secret_names" {
  description = "Names of application secrets for each environment"
  type        = set(string)
}
