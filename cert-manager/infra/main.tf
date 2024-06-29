/**
 * Main resources for Cert Manager.
 *
 * Copyright 2023 Translucent Computing Inc.
 */

locals {
  namespace = data.terraform_remote_state.gke_man.outputs.kubert_ingress_namespace
  short_lived_certs = ["linkerd-identity-issuer"]

  metrics  = <<EOF
# Metrics Parameters
metrics:
  enabled: ${var.enable_metrics}
  serviceMonitor:
    enabled: true
EOF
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
    local.metrics
  ]

  # set the leader election namespace
  set {
    name  = "leaderElection.namespace"
    value = local.namespace
  }

  # Conditional set for metrics
  dynamic "set" {
    for_each = var.enable_metrics ? [1] : []
    content {
      name  = "metrics.serviceMonitor.labels.${data.terraform_remote_state.prom_stack[0].outputs.prometheus_selector_key}"
      value = data.terraform_remote_state.prom_stack[0].outputs.prometheus_selector_value
    }
  }
}
