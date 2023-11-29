resource "helm_release" "external-dns" {
  chart             = "external-dns"
  name              = "external-dns"
  namespace         = var.kubernetes_deployment_configuration.namespace
  repository        = "https://charts.bitnami.com/bitnami"
  version           = "6.28.5"
  create_namespace  = true

  set {
    name = "server\\.resources"
    value = yamlencode({
      limits = {
        cpu    = "200m"
        memory = "50Mi"
      }
      requests = {
        cpu    = "100m"
        memory = "30Mi"
      }
    })
  }
}
