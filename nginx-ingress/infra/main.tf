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
  prometheusRule:
    rules:
      - alert: IngressConfigFailed
        expr: count(nginx_ingress_controller_config_last_reload_successful == 0) > 0
        for: 1s
        labels:
          severity: ${data.terraform_remote_state.prom_stack.outputs.alert_severity_critical}
        annotations:
          description: Bad ingress config - Nginx config test failed
          summary: uninstall the latest ingress changes to allow config reloads to resume
      - alert: IngressCertificateExpiry
        expr: (avg(nginx_ingress_controller_ssl_expire_time_seconds) by (host) - time()) < 604800
        for: 1s
        labels:
          severity: ${data.terraform_remote_state.prom_stack.outputs.alert_severity_critical}
        annotations:
          description: SSL certificate(s) will expire in less then a week
          summary: renew expiring certificates to avoid downtime
      - alert: IngressTooMany500s
        expr: 100 * ( sum( nginx_ingress_controller_requests{status=~"5.+"} ) / sum(nginx_ingress_controller_requests) ) > 10
        for: 1m
        labels:
          severity: ${data.terraform_remote_state.prom_stack.outputs.alert_severity_warning}
        annotations:
          description: Too many 5XXs
          summary: More than 5% of all requests returned 5XX, this requires your attention
      - alert: IngressTooMany400s
        expr: 100 * ( sum( nginx_ingress_controller_requests{status=~"4.+"} ) / sum(nginx_ingress_controller_requests) ) > 10
        for: 1m
        labels:
          severity: ${data.terraform_remote_state.prom_stack.outputs.alert_severity_warning}
        annotations:
          description: Too many 4XXs
          summary: More than 5% of all requests returned 4XX, this requires your attention
      - alert: IngressLatencyHigh
        expr: histogram_quantile(0.99, sum(rate(nginx_ingress_controller_request_duration_seconds_bucket{ingress!=""}[2m])) by (le, ingress)) > 3
        for: 5m
        labels:
          severity: ${data.terraform_remote_state.prom_stack.outputs.alert_severity_warning}
        annotations:
          summary: Latency high - Ingress {{ $labels.ingress }}
          description: "Nginx p99 latency is higher than 3 seconds"
EOF
}

# Deploy Nginx Ingress Controller chart
resource "helm_release" "nginx_ingress_controller" {
  repository       = "oci://registry-1.docker.io/bitnamicharts"
  chart            = "nginx-ingress-controller"

  name             = var.chart_release_name
  version          = var.chart_version
  namespace        = local.namespace

  # increase timeout a bit
  timeout          = 600

  # recreate if needed
  force_update     = true

  # helm values
  values = [
    "${file("values.yaml")}",
    yamlencode({resources=var.resources}),
    yamlencode({defaultBackend={resources=var.backend_resources}}),
    local.metrics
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

  set {
    name = "metrics.serviceMonitor.labels.${data.terraform_remote_state.prom_stack.outputs.prometheus_selector_key}"
    value = data.terraform_remote_state.prom_stack.outputs.prometheus_selector_value
  }
  set {
    name = "metrics.prometheusRule.additionalLabels.${data.terraform_remote_state.prom_stack.outputs.prometheus_selector_key}"
    value = data.terraform_remote_state.prom_stack.outputs.prometheus_selector_value
  }
}

resource "kubernetes_config_map" "dashboards_1" {
  metadata {
    namespace = local.namespace
    name = "ingress-controller-dashboards"
    labels = {
      "${data.terraform_remote_state.prom_stack.outputs.grafana_dashboard_label_key}" = "${data.terraform_remote_state.prom_stack.outputs.grafana_dashboard_label_value}"
    }
  }
  data = {
    "ingress-controller.json" = file("${path.module}/dashboard/main.json")
  }
}
