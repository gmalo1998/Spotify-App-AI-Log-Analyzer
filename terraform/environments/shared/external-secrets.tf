
# =====================================================
# EXTERNAL SECRETS OPERATOR - IAM ROLE
# =====================================================

data "aws_caller_identity" "current" {}

data "aws_region" "current" {}

resource "aws_iam_role" "external_secrets" {
  name = "spotify-external-secrets-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Effect = "Allow"

      Principal = {
        Service = "pods.eks.amazonaws.com"
      }

      Action = [
        "sts:AssumeRole",
        "sts:TagSession"
      ]

      Condition = {
        StringEquals = {
          "aws:RequestTag/kubernetes-namespace" = "external-secrets"

          "aws:RequestTag/kubernetes-service-account" = "external-secrets"
        }

        ArnEquals = {
          "aws:SourceArn" = module.eks.cluster_arn
        }
      }
    }]
  })

  tags = {
    Name        = "spotify-external-secrets-role"
    Environment = "shared"
    Project     = "Spotify"
    ManagedBy   = "Terraform"
  }
}


# =====================================================
# EXTERNAL SECRETS - AWS SECRETS MANAGER PERMISSIONS
# =====================================================

resource "aws_iam_role_policy" "external_secrets" {
  name = "spotify-external-secrets-read-policy"
  role = aws_iam_role.external_secrets.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Effect = "Allow"

      Action = [
        "secretsmanager:GetSecretValue",
        "secretsmanager:DescribeSecret"
      ]

      Resource = [
        "arn:aws:secretsmanager:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:secret:spotify/frontend/dev-*",
        "arn:aws:secretsmanager:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:secret:spotify/frontend/qa-*",
        "arn:aws:secretsmanager:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:secret:spotify/frontend/prod-*"
      ]
    }]
  })
}


# =====================================================
# EKS POD IDENTITY ASSOCIATION
# =====================================================

resource "aws_eks_pod_identity_association" "external_secrets" {
  cluster_name    = module.eks.cluster_name
  namespace       = "external-secrets"
  service_account = "external-secrets"

  role_arn = aws_iam_role.external_secrets.arn

  depends_on = [
    module.eks,
    aws_iam_role_policy.external_secrets
  ]

  tags = {
    Name        = "spotify-external-secrets-pod-identity"
    Environment = "shared"
    Project     = "Spotify"
    ManagedBy   = "Terraform"
  }
}


# =====================================================
# EXTERNAL SECRETS OPERATOR - HELM INSTALLATION
# =====================================================

resource "helm_release" "external_secrets" {
  name       = "external-secrets"
  repository = "https://charts.external-secrets.io"
  chart      = "external-secrets"
  version    = "2.15.0"

  namespace        = "external-secrets"
  create_namespace = true

  set {
    name  = "installCRDs"
    value = "true"
  }

  set {
    name  = "serviceAccount.create"
    value = "true"
  }

  set {
    name  = "serviceAccount.name"
    value = "external-secrets"
  }

  wait    = true
  timeout = 600

  depends_on = [
    aws_eks_pod_identity_association.external_secrets
  ]
}
