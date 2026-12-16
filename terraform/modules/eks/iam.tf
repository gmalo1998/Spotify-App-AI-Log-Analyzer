
# =====================================================
# EKS CLUSTER IAM ROLE
# =====================================================

resource "aws_iam_role" "cluster" {
  name = "spotify-eks-cluster-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Effect = "Allow"

      Principal = {
        Service = "eks.amazonaws.com"
      }

      Action = "sts:AssumeRole"
    }]
  })

  tags = {
    Name      = "spotify-eks-cluster-role"
    Project   = "Spotify"
    ManagedBy = "Terraform"
  }
}

resource "aws_iam_role_policy_attachment" "cluster" {
  role       = aws_iam_role.cluster.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}


# =====================================================
# EKS NODE GROUP IAM ROLE
# =====================================================

resource "aws_iam_role" "node_group" {
  name = "spotify-eks-node-group-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Effect = "Allow"

      Principal = {
        Service = "ec2.amazonaws.com"
      }

      Action = "sts:AssumeRole"
    }]
  })

  tags = {
    Name        = "spotify-eks-node-group-role"
    Environment = "shared"
    Project     = "Spotify"
    ManagedBy   = "Terraform"
  }
}


# Keep existing Terraform resource addresses unchanged

resource "aws_iam_role_policy_attachment" "worker_node" {
  role       = aws_iam_role.node_group.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
}

resource "aws_iam_role_policy_attachment" "cni" {
  role       = aws_iam_role.node_group.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
}

resource "aws_iam_role_policy_attachment" "ecr_read" {
  role       = aws_iam_role.node_group.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}


# =====================================================
# DEV BACKEND POD IDENTITY IAM ROLE
# =====================================================

resource "aws_iam_role" "backend_dev_pod_identity" {
  name = "spotify-backend-dev-pod-identity-role"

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
          "aws:RequestTag/kubernetes-namespace"       = "dev"
          "aws:RequestTag/kubernetes-service-account" = "spotify-backend-sa"
        }

        ArnEquals = {
          "aws:SourceArn" = "arn:aws:eks:us-east-1:975324005004:cluster/spotify-eks"
        }
      }
    }]
  })

  tags = {
    Name        = "spotify-backend-dev-pod-identity-role"
    Environment = "dev"
    Project     = "Spotify"
    ManagedBy   = "Terraform"
  }
}


# =====================================================
# DEV BACKEND SECRETS MANAGER PERMISSIONS
# =====================================================

resource "aws_iam_role_policy" "backend_dev_secrets" {
  name = "spotify-backend-dev-secrets-policy"
  role = aws_iam_role.backend_dev_pod_identity.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Effect = "Allow"

      Action = [
        "secretsmanager:GetSecretValue",
        "secretsmanager:DescribeSecret"
      ]

      Resource = "arn:aws:secretsmanager:us-east-1:975324005004:secret:spotify/backend/dev-*"
    }]
  })
}



# =====================================================
# QA BACKEND POD IDENTITY IAM ROLE
# =====================================================

resource "aws_iam_role" "backend_qa_pod_identity" {
  name = "spotify-backend-qa-pod-identity-role"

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
          "aws:RequestTag/kubernetes-namespace"       = "qa"
          "aws:RequestTag/kubernetes-service-account" = "spotify-backend-sa"
        }

        ArnEquals = {
          "aws:SourceArn" = "arn:aws:eks:us-east-1:975324005004:cluster/spotify-eks"
        }
      }
    }]
  })

  tags = {
    Name        = "spotify-backend-qa-pod-identity-role"
    Environment = "qa"
    Project     = "Spotify"
    ManagedBy   = "Terraform"
  }
}


# =====================================================
# QA BACKEND SECRETS MANAGER PERMISSIONS
# =====================================================

resource "aws_iam_role_policy" "backend_qa_secrets" {
  name = "spotify-backend-qa-secrets-policy"
  role = aws_iam_role.backend_qa_pod_identity.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Effect = "Allow"

      Action = [
        "secretsmanager:GetSecretValue",
        "secretsmanager:DescribeSecret"
      ]

      Resource = "arn:aws:secretsmanager:us-east-1:975324005004:secret:spotify/backend/qa-*"
    }]
  })
}
