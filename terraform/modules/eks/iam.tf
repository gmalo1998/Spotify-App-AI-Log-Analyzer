
# -----------------------------------------
# DEV Backend Pod Identity IAM Role
# -----------------------------------------

resource "aws_iam_role" "backend_dev_pod_identity" {
  name = "spotify-backend-dev-pod-identity-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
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
            "aws:RequestTag/kubernetes-namespace" = "dev"
            "aws:RequestTag/kubernetes-service-account" = "spotify-backend-sa"
          }

          ArnEquals = {
            "aws:SourceArn" = "arn:aws:eks:us-east-1:975324005004:cluster/spotify-eks"
          }
        }
      }
    ]
  })

  tags = {
    Name        = "spotify-backend-dev-pod-identity-role"
    Environment = "dev"
    Project     = "Spotify"
    ManagedBy   = "Terraform"
  }
}

# -----------------------------------------
# DEV Backend Secrets Manager Permissions
# -----------------------------------------

resource "aws_iam_role_policy" "backend_dev_secrets" {
  name = "spotify-backend-dev-secrets-policy"
  role = aws_iam_role.backend_dev_pod_identity.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Action = [
          "secretsmanager:GetSecretValue",
          "secretsmanager:DescribeSecret"
        ]

        Resource = "arn:aws:secretsmanager:us-east-1:975324005004:secret:spotify/backend/dev-*"
      }
    ]
  })
}
