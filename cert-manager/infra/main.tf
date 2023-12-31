/**
 * Main resources for Cert Manager.
 *
 * Copyright 2023 Translucent Computing Inc.
 */

# Deploy Cert manager chart
resource "helm_release" "cert_manager" {
  repository       = "oci://registry-1.docker.io/bitnamicharts"
  chart            = "cert-manager"

  name             = var.chart_release_name
  version          = var.chart_version
  namespace        = data.terraform_remote_state.gke_man.outputs.kubert_ingress_namespace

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
    value = data.terraform_remote_state.gke_man.outputs.kubert_ingress_namespace
  }
}
