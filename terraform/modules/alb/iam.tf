
# =====================================================
# AWS LOAD BALANCER CONTROLLER IAM ROLE
# =====================================================

resource "aws_iam_role" "load_balancer_controller" {
  name = "${var.project_name}-aws-load-balancer-controller-role"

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
          "aws:RequestTag/kubernetes-namespace" = var.namespace

          "aws:RequestTag/kubernetes-service-account" = var.service_account
        }

        ArnEquals = {
          "aws:SourceArn" = var.cluster_arn
        }
      }
    }]
  })

  tags = {
    Name        = "${var.project_name}-aws-load-balancer-controller-role"
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}

# =====================================================
# AWS LOAD BALANCER CONTROLLER IAM POLICY
# =====================================================

resource "aws_iam_policy" "load_balancer_controller" {
  name        = "${var.project_name}-AWS-Load-Balancer-Controller-Policy"
  description = "Official AWS Load Balancer Controller permissions"

  policy = file("${path.module}/iam_policy.json")

  tags = {
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}

# =====================================================
# ATTACH POLICY TO IAM ROLE
# =====================================================

resource "aws_iam_role_policy_attachment" "load_balancer_controller" {
  role       = aws_iam_role.load_balancer_controller.name
  policy_arn = aws_iam_policy.load_balancer_controller.arn
}
