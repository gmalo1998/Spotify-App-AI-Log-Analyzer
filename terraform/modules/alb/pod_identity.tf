
# =====================================================
# AWS LOAD BALANCER CONTROLLER POD IDENTITY
# =====================================================

resource "aws_eks_pod_identity_association" "load_balancer_controller" {
  cluster_name    = var.cluster_name
  namespace       = var.namespace
  service_account = var.service_account

  role_arn = aws_iam_role.load_balancer_controller.arn

  depends_on = [
    aws_iam_role_policy_attachment.load_balancer_controller
  ]

  tags = {
    Name        = "${var.project_name}-load-balancer-controller-pod-identity"
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
}
