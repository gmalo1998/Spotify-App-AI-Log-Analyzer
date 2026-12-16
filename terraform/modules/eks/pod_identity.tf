
# -----------------------------------------
# DEV Backend EKS Pod Identity Association
# -----------------------------------------

resource "aws_eks_pod_identity_association" "backend_dev" {
  cluster_name    = aws_eks_cluster.main.name
  namespace       = "dev"
  service_account = "spotify-backend-sa"

  role_arn = aws_iam_role.backend_dev_pod_identity.arn

  depends_on = [
    aws_eks_addon.pod_identity_agent,
    aws_iam_role_policy.backend_dev_secrets
  ]

  tags = {
    Name        = "spotify-backend-dev-pod-identity"
    Environment = "dev"
    Project     = "Spotify"
    ManagedBy   = "Terraform"
  }
}



# -----------------------------------------
# QA Backend EKS Pod Identity Association
# -----------------------------------------

resource "aws_eks_pod_identity_association" "backend_qa" {
  cluster_name    = aws_eks_cluster.main.name
  namespace       = "qa"
  service_account = "spotify-backend-sa"

  role_arn = aws_iam_role.backend_qa_pod_identity.arn

  depends_on = [
    aws_eks_addon.pod_identity_agent,
    aws_iam_role_policy.backend_qa_secrets
  ]

  tags = {
    Name        = "spotify-backend-qa-pod-identity"
    Environment = "qa"
    Project     = "Spotify"
    ManagedBy   = "Terraform"
  }
}
