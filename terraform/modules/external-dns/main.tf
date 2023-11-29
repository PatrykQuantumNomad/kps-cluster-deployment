resource "helm_release" "external-dns" {
  name             = "external-dns"
  repository       = "https://charts.bitnami.com/bitnami"
  chart            = "external-dns"
  version          = "6.28.5"
  namespace        = var.kubernetes_deployment_configuration.namespace
  create_namespace = true

  # helm values
  values = ["${file("helm_values.yaml")}"]
}
