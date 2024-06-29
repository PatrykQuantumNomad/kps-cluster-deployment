/*
This Terraform configuration file is responsible for setting up monitoring and alerting for
the External DNS using Prometheus and Grafana. It includes conditional resources to
enable metrics and create necessary Kubernetes ConfigMaps and Prometheus rules based on the
'enable_metrics' variable. The configuration retrieves remote state outputs from the Prometheus
stack to integrate dashboards and alert rules for the External DNS.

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

resource "kubernetes_config_map" "dashboards" {
  count   = var.enable_metrics ? 1 : 0
  metadata {
    namespace = local.namespace
    name = "external-dns-dashboards"
    labels = {
      (local.grafana_dashboard_label_key != null ? local.grafana_dashboard_label_key : "") = (local.grafana_dashboard_label_value != null ? local.grafana_dashboard_label_value : "")
    }
  }
  data = {
    "external-dsn.json" = file("${path.module}/dashboard/main.json")
  }
}
