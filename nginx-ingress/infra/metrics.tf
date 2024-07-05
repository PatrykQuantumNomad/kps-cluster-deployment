/*
This Terraform configuration file is responsible for setting up monitoring and alerting for
the NGINX Ingress Controller using Prometheus and Grafana. It includes conditional resources to
enable metrics and create necessary Kubernetes ConfigMaps and Prometheus rules based on the
'enable_metrics' variable. The configuration retrieves remote state outputs from the Prometheus
stack to integrate dashboards and alert rules for the NGINX Ingress Controller.

Usage:
- Set the variable 'enable_metrics' to 'true' to enable metrics and deploy the monitoring resources.
- When 'enable_metrics' is 'false', the monitoring resources will not be deployed.

Variables:
- enable_metrics: A boolean variable to control whether metrics and monitoring resources
  should be deployed.

Dependencies:
- Requires a Prometheus and Grafana stack deployed and configured to use the outputs for
  dashboard labels and alert rules.
- The Prometheus stack's state must be accessible via Terraform remote state.

Conditional Logic:
- The file uses conditional logic to define local values and resources, ensuring that resources
  are only created when metrics are enabled.
*/

locals {

  grafana_dashboard_label_key = try(data.terraform_remote_state.prom_stack[0].outputs.grafana_dashboard_label_key, null)
  grafana_dashboard_label_value = try(data.terraform_remote_state.prom_stack[0].outputs.grafana_dashboard_label_value, null)
  prometheus_selector_key = try(data.terraform_remote_state.prom_stack[0].outputs.prometheus_selector_key, null)
  prometheus_selector_value = try(data.terraform_remote_state.prom_stack[0].outputs.prometheus_selector_value, null)
  alert_severity_critical = try(data.terraform_remote_state.prom_stack[0].outputs.alert_severity_critical, null)
  alert_severity_info = try(data.terraform_remote_state.prom_stack[0].outputs.alert_severity_info, null)
  alert_severity_warning = try(data.terraform_remote_state.prom_stack[0].outputs.alert_severity_warning, null)

  metrics_prom_rules = <<EOF
metrics:
  prometheusRule:
    rules:
      - alert: IngressConfigFailed
        expr: count(nginx_ingress_controller_config_last_reload_successful == 0) > 0
        for: 1s
        labels:
          severity: ${(local.alert_severity_critical != null ? local.alert_severity_critical : "")}
        annotations:
          description: Bad ingress config - Nginx config test failed
          summary: uninstall the latest ingress changes to allow config reloads to resume
      - alert: IngressCertificateExpiry
        expr: (avg(nginx_ingress_controller_ssl_expire_time_seconds) by (host) - time()) < 604800
        for: 1s
        labels:
          severity: ${(local.alert_severity_critical != null ? local.alert_severity_critical : "")}
        annotations:
          description: SSL certificate(s) will expire in less then a week
          summary: renew expiring certificates to avoid downtime
      - alert: IngressTooMany500s
        expr: 100 * ( sum( nginx_ingress_controller_requests{status=~"5.+"} ) / sum(nginx_ingress_controller_requests) ) > 10
        for: 1m
        labels:
          severity: ${(local.alert_severity_warning != null ? local.alert_severity_warning : "")}
        annotations:
          description: Too many 5XXs
          summary: More than 5% of all requests returned 5XX, this requires your attention
      - alert: IngressTooMany400s
        expr: 100 * ( sum( nginx_ingress_controller_requests{status=~"4.+"} ) / sum(nginx_ingress_controller_requests) ) > 10
        for: 1m
        labels:
          severity: ${(local.alert_severity_warning != null ? local.alert_severity_warning : "")}
        annotations:
          description: Too many 4XXs
          summary: More than 5% of all requests returned 4XX, this requires your attention
      - alert: IngressLatencyHigh
        expr: histogram_quantile(0.99, sum(rate(nginx_ingress_controller_request_duration_seconds_bucket{ingress!=""}[2m])) by (le, ingress)) > 3
        for: 5m
        labels:
          severity: ${(local.alert_severity_warning != null ? local.alert_severity_warning : "")}
        annotations:
          summary: Latency high - Ingress {{ $labels.ingress }}
          description: "Nginx p99 latency is higher than 3 seconds"
EOF
}

# Retrieve Prom stack from TF state
data "terraform_remote_state" "prom_stack" {
  count   = var.enable_metrics ? 1 : 0
  backend = "gcs"
  config = {
    bucket = var.data_prom_stack_bucket
    prefix = var.data_prom_stack_bucket_prefix
  }
}

resource "kubernetes_config_map" "dashboards_0" {
  count   = var.enable_metrics ? 1 : 0
  metadata {
    namespace = local.namespace
    name = "ingress-controller-metrics-dashboards"
    labels = {
      (local.grafana_dashboard_label_key != null ? local.grafana_dashboard_label_key : "") = (local.grafana_dashboard_label_value != null ? local.grafana_dashboard_label_value : "")
    }
  }
  data = {
    "ingress-controller.json" = file("${path.module}/dashboard/metrics.json")
  }
}
resource "kubernetes_config_map" "dashboards_1" {
  count   = var.enable_metrics ? 1 : 0
  metadata {
    namespace = local.namespace
    name = "ingress-controller-logs-dashboards"
    labels = {
      (local.grafana_dashboard_label_key != null ? local.grafana_dashboard_label_key : "") = (local.grafana_dashboard_label_value != null ? local.grafana_dashboard_label_value : "")
    }
  }
  data = {
    "ingress-controller-logs.json" = file("${path.module}/dashboard/access-logs.json")
  }
}
