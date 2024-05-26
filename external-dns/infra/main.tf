/**
 * Main resources for External DNS.
 *
 * Copyright 2023 Translucent Computing Inc.
 */

locals {
  external_dns_secret_name = "external-dns-sa"
  external_dns_secert_key_name = "credentials.json"

  namespace = data.terraform_remote_state.gke_man.outputs.kubert_ingress_namespace
}

# Create service account for Cloud DNS access
module "dns_sa" {
  source            = "../../../../../../modules/iam_service_account"
  project_id        = var.project_id
  name              = var.external_service_account_name
  generate_key      = true
  iam_project_roles = {
    "${var.project_id}" = ["roles/dns.admin"]
  }
}

# Save the SA key into kubernetes secret
resource "kubernetes_secret" "sa" {
  metadata {
    name      = local.external_dns_secret_name
    namespace = local.namespace
  }
  data = {
    "${local.external_dns_secert_key_name}" = base64decode(module.dns_sa.key.private_key)
  }
}

# Deploy External DNS chart
resource "helm_release" "external_dns" {
  depends_on       = [kubernetes_secret.sa]
  repository       = "oci://registry-1.docker.io/bitnamicharts"
  chart            = "external-dns"

  name             = var.chart_release_name
  version          = var.chart_version
  namespace        = local.namespace

  # helm values
  values = [
    "${file("values.yaml")}",
    yamlencode({resources=var.resources}),
  ]

  # Google project
  set {
    name  = "google.project"
    value = var.project_id
  }

  # Service accounts used for Cloud DNS updates
  set {
    name  = "google.serviceAccountSecret"
    value = local.external_dns_secret_name
  }

  set_list {
    name = "ingressClassFilters"
    value = [data.terraform_remote_state.ingress.outputs.ingress_class_name]
  }

  set {
    name = "metrics.serviceMonitor.labels.${data.terraform_remote_state.prom_stack.outputs.prometheus_selector_key}"
    value = data.terraform_remote_state.prom_stack.outputs.prometheus_selector_value
  }
}

resource "kubernetes_config_map" "dashboards" {
  metadata {
    namespace = local.namespace
    name = "external-dns-dashboards"
    labels = {
      "${data.terraform_remote_state.prom_stack.outputs.grafana_dashboard_label_key}" = "${data.terraform_remote_state.prom_stack.outputs.grafana_dashboard_label_value}"
    }
  }
  data = {
    "external-dsn.json" = file("${path.module}/dashboard/main.json")
  }
}
