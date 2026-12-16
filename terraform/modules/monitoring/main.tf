
resource "helm_release" "kube_prometheus_stack" {
  name             = "kube-prometheus-stack"
  repository       = "https://prometheus-community.github.io/helm-charts"
  chart            = "kube-prometheus-stack"
  version          = "58.2.1"
  namespace        = "monitoring"
  create_namespace = true

  wait    = true
  timeout = 900

  values = [
    yamlencode({
      grafana = {
        enabled = true
        persistence = {
          enabled = false
        }
      }

      prometheus = {
        enabled = true

        prometheusSpec = {
          retention = "7d"

          resources = {
            requests = {
              cpu    = "200m"
              memory = "512Mi"
            }
            limits = {
              cpu    = "500m"
              memory = "1Gi"
            }
          }
        }
      }

      alertmanager = {
        enabled = true
      }

      nodeExporter = {
        enabled = true
      }

      kubeStateMetrics = {
        enabled = true
      }
    })
  ]
}
