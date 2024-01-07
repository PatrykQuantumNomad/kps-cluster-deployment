/**
 * Main resource for Nginx Ingress Controller.
 *
 * Copyright 2023 Translucent Computing Inc.
 */

data "google_secret_manager_secret_version" "maxmind_license_key" {
  secret = var.maxmind_license_key_secrete_name
}

# Deploy Nginx Ingress Controller chart
resource "helm_release" "nginx_ingress_controller" {
  repository       = "oci://registry-1.docker.io/bitnamicharts"
  chart            = "nginx-ingress-controller"

  name             = var.chart_release_name
  version          = var.chart_version
  namespace        = data.terraform_remote_state.gke_man.outputs.kubert_ingress_namespace

  # increase timeout a bit
  timeout          = 600

  # recreate if needed
  force_update     = true

  # helm values
  values = [
    "${file("values.yaml")}",
    yamlencode({resources=var.resources}),
    yamlencode({defaultBackend={resources=var.backend_resources}})
  ]

  # Set MaxMind db license key
  set_sensitive {
    name  = "maxmindLicenseKey"
    value = data.google_secret_manager_secret_version.maxmind_license_key.secret_data
  }

  # Set IP address
  set {
    name  = "service.loadBalancerIP"
    value = data.terraform_remote_state.vpc.outputs.gke_ingress_ip.address
  }

  # Ingress class
  set {
    name = "ingressClassResource.name"
    value = var.ingress_class_resource_name
  }
  set {
    name = "ingressClassResource.controllerClass"
    value = var.ingress_class_resource_controller_class
  }
}
