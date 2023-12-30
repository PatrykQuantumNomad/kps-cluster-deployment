/**
 * Main rsources for External DNS.
 *
 * Copyright 2023 Translucent Computing Inc.
 */

locals {
  external_dns_secret_name = "external-dns-sa"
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
    namespace = data.terraform_remote_state.gke_man.outputs.kubert_ingress_namespace
  }
  data = {
    "credentials.json" = base64decode(module.dns_sa.key.private_key)
  }
}

# Deploy External DNS chart
resource "helm_release" "external-dns" {
  depends_on       = [kubernetes_secret.sa]
  name             = "external-dns"
  repository       = "oci://registry-1.docker.io/bitnamicharts"
  chart            = var.chart_release_name
  version          = var.chart_version
  namespace        = data.terraform_remote_state.gke_man.outputs.kubert_ingress_namespace
  create_namespace = false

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
}
