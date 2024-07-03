/**
 * Main resource for Nginx Ingress Controller.
 *
 * Copyright 2023 Translucent Computing Inc.
 */

data "google_secret_manager_secret_version" "maxmind_license_key" {
  secret = var.maxmind_license_key_secrete_name
}

locals {

    namespace = data.terraform_remote_state.gke_man.outputs.kubert_ingress_namespace

    metrics = <<EOF
metrics:
  enabled: ${var.enable_metrics}
  serviceMonitor:
    enabled: ${var.enable_metrics}
  prometheusRule:
    enabled: ${var.enable_metrics}
EOF
}

# Deploy Nginx Ingress Controller chart
resource "helm_release" "nginx_ingress_controller" {
  repository       = "oci://registry-1.docker.io/bitnamicharts"
  chart            = "nginx-ingress-controller"

  name             = var.chart_release_name
  version          = var.chart_version
  namespace        = local.namespace

  # recreate if needed
  force_update     = true

  # helm values
  values = [
    "${file("values.yaml")}",
    yamlencode({resources=var.resources}),
    yamlencode({defaultBackend={resources=var.backend_resources}}),
    local.metrics,
    var.enable_metrics ? local.metrics_prom_rules : ""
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

  # Conditional set for metrics
  dynamic "set" {
    for_each = var.enable_metrics ? [1] : []
    content {
      name = "metrics.serviceMonitor.labels.${data.terraform_remote_state.prom_stack[0].outputs.prometheus_selector_key}"
      value = data.terraform_remote_state.prom_stack[0].outputs.prometheus_selector_value
    }
  }
  # Conditional set for metrics
  dynamic "set" {
    for_each = var.enable_metrics ? [1] : []
    content {
      name = "metrics.prometheusRule.additionalLabels.${data.terraform_remote_state.prom_stack[0].outputs.prometheus_selector_key}"
      value = data.terraform_remote_state.prom_stack[0].outputs.prometheus_selector_value
    }
  }
}

# resource "kubernetes_config_map" "ip_masq_agent" {
#   metadata {
#     name = "ip-masq-agent"
#     namespace = "kube-system"
#   }
#   data = {
#     config = <<EOF
# nonMasqueradeCIDRs:
#   - 34.130.9.49/32
#   - 130.211.0.0/22
#   - 35.191.0.0/16
# masqLinkLocal: false
# resyncInterval: 60s
# EOF
#   }
# }

# resource "kubernetes_daemonset" "ip_masq_agent" {
#   metadata {
#     name = "ip-masq-agent"
#     namespace = "kube-system"
#   }

#   spec {
#     selector {
#       match_labels = {
#         "k8s-app" = "ip-masq-agent"
#       }
#     }

#     template {
#       metadata {
#         labels = {
#           "k8s-app" = "ip-masq-agent"
#         }
#       }

#       spec {
#         host_network = true

#         container {
#           name  = "ip-masq-agent"
#           image = "gke.gcr.io/ip-masq-agent:v2.9.3-gke.5@sha256:c75a164d6011c7da7084da0fddfc7419914025e092741c3c230cec1589a1a06b"

#           args = [
#             "--masq-chain=IP-MASQ"
#             # Uncomment the following line to non-masquerade reserved IP ranges by default.
#             # "--nomasq-all-reserved-ranges"
#           ]

#           security_context {
#             privileged = true
#           }

#           volume_mount {
#             name       = "config-volume"
#             mount_path = "/etc/config"
#           }
#         }

#         volume {
#           name = "config-volume"

#           config_map {
#             name = kubernetes_config_map.ip_masq_agent.metadata[0].name
#             optional = true

#             items {
#               key  = "config"
#               path = "ip-masq-agent"
#             }
#           }
#         }

#         toleration {
#           effect   = "NoSchedule"
#           operator = "Exists"
#         }

#         toleration {
#           effect   = "NoExecute"
#           operator = "Exists"
#         }

#         toleration {
#           key      = "CriticalAddonsOnly"
#           operator = "Exists"
#         }
#       }
#     }
#   }
# }
