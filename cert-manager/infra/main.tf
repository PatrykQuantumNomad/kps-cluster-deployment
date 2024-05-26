/**
 * Main resources for Cert Manager.
 *
 * Copyright 2023 Translucent Computing Inc.
 */

locals {
  namespace = data.terraform_remote_state.gke_man.outputs.kubert_ingress_namespace
}

# Deploy Cert manager chart
resource "helm_release" "cert_manager" {
  repository       = "oci://registry-1.docker.io/bitnamicharts"
  chart            = "cert-manager"

  name             = var.chart_release_name
  version          = var.chart_version
  namespace        = local.namespace

  # helm values
  values = [
    "${file("values.yaml")}",
    yamlencode({controller={resources=var.controller_resources}}),
    yamlencode({webhook={resources=var.webhook_resources}}),
    yamlencode({cainjector={resources=var.cainjector_resources}}),
  ]

  # set the leader election namespace
  set {
    name  = "leaderElection.namespace"
    value = local.namespace
  }

  set {
    name = "metrics.serviceMonitor.labels.${data.terraform_remote_state.prom_stack.outputs.prometheus_selector_key}"
    value = data.terraform_remote_state.prom_stack.outputs.prometheus_selector_value
  }
}

resource "kubernetes_config_map" "dashboards" {
  metadata {
    namespace = local.namespace
    name = "cert-manger-dashboards"
    labels = {
      "${data.terraform_remote_state.prom_stack.outputs.grafana_dashboard_label_key}" = "${data.terraform_remote_state.prom_stack.outputs.grafana_dashboard_label_value}"
    }
  }
  data = {
    "cert-manager.json" = file("${path.module}/dashboard/main.json")
  }
}
