/*

This Terraform configuration file is responsible for setting up the monitoring and alerting for
cert-manager using Prometheus and Grafana. It conditionally includes resources to enable metrics
and create necessary Kubernetes ConfigMaps and Prometheus rules based on the 'enable_metrics'
variable. The configuration retrieves remote state outputs from the Prometheus stack to integrate
dashboards and alert rules for cert-manager.

Usage:
- Set the variable 'enable_metrics' to 'true' to enable metrics and deploy the monitoring resources.
- When 'enable_metrics' is 'false', the monitoring resources will not be deployed.

Variables:
- enable_metrics: A boolean variable to control whether metrics and monitoring
  resources should be deployed.

Dependencies:
- Requires a Prometheus and Grafana stack deployed and configured to use the outputs for
  dashboard labels and alert rules.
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
  count = var.enable_metrics ? 1 : 0
  metadata {
    namespace = local.namespace
    name = "cert-manger-dashboards"
    labels = {
      (local.grafana_dashboard_label_key != null ? local.grafana_dashboard_label_key : "") = (local.grafana_dashboard_label_value != null ? local.grafana_dashboard_label_value : "")
    }
  }
  data = {
    "cert-manager.json" = file("${path.module}/dashboard/main.json")
  }
}

# Create Prometheus rule alerts
resource "kubernetes_manifest" "prometheus_cert_manager_alert_rules" {
  count      = var.enable_metrics ? 1 : 0
  depends_on = [helm_release.cert_manager]
  manifest = {
    "apiVersion" = "monitoring.coreos.com/v1"
    "kind" = "PrometheusRule"
    "metadata" = {
      "labels" = {
        (local.prometheus_selector_key != null ? local.prometheus_selector_key : "") = (local.prometheus_selector_value != null ? local.prometheus_selector_value : "")
      }
      "name" = "cert-manager-rules"
      "namespace" = local.namespace
    }
    "spec" = {
      "groups" = [
          {
            "name" = "cert-manager"
            "rules" = [
              {
                "alert" = "CertManagerAbsent"
                "expr" = "absent(up{job='cert-manager-controller-metrics'})"
                "for" = "10m"
                "labels" = {
                  "severity" = (local.alert_severity_critical != null ? local.alert_severity_critical : "")
                },
                "annotations" = {
                  "summary" = "Cert Manager has disappeared from Prometheus service discovery."
                  "description" = "New certificates will not be able to be minted, and existing ones can't be renewed until cert-manager is back."
                  "runbook_url" = "https://gitlab.com/uneeq-oss/cert-manager-mixin/-/blob/master/RUNBOOK.md#certmanagerabsent"
                },
              },{
                "alert" = "CertificateExpiresWithin2Weeks"
                "annotations" = {
                  "description" = "The domain that this cert covers will be unavailable after {{ $value | humanizeDuration }}. Clients using endpoints that this cert protects will start to fail in {{ $value | humanizeDuration }}."
                  "runbook_url" = "https://gitlab.com/uneeq-oss/cert-manager-mixin/-/blob/master/RUNBOOK.md#certmanagercertexpirysoon"
                  "summary" = "The cert `{{ $labels.name }}` is {{ $value | humanizeDuration }} from expiry, it should have renewed over a week ago."
                }
                "expr" = "avg by (name, namespace)(certmanager_certificate_expiration_timestamp_seconds - time()) <= 1209600 and on(name) (certmanager_certificate_expiration_timestamp_seconds{name!~'${join("|", local.short_lived_certs)}'})"
                "for" = "24h"
                "labels" = {
                  "severity" = (local.alert_severity_info != null ? local.alert_severity_info : "")
                }
              },{
                "alert" = "CertificateExpiresWithin1Week"
                "annotations" = {
                  "description" = "The domain that this cert covers will be unavailable after {{ $value | humanizeDuration }}. Clients using endpoints that this cert protects will start to fail in {{ $value | humanizeDuration }}."
                  "runbook_url" = "https://gitlab.com/uneeq-oss/cert-manager-mixin/-/blob/master/RUNBOOK.md#certmanagercertexpirysoon"
                  "summary" = "The cert `{{ $labels.name }}` is {{ $value | humanizeDuration }} from expiry, it should have renewed over a week ago."
                }
                "expr" = "avg by (name, namespace)(certmanager_certificate_expiration_timestamp_seconds - time()) <= 604800 and on(name) (certmanager_certificate_expiration_timestamp_seconds{name!~'${join("|", local.short_lived_certs)}'})"
                "for" = "12h"
                "labels" = {
                  "severity" = (local.alert_severity_warning != null ? local.alert_severity_warning : "")
                }
              },{
                "alert" = "CertificateExpiresWithin2Days"
                "annotations" = {
                  "description" = "The domain that this cert covers will be unavailable after {{ $value | humanizeDuration }}. Clients using endpoints that this cert protects will start to fail in {{ $value | humanizeDuration }}."
                  "runbook_url" = "https://gitlab.com/uneeq-oss/cert-manager-mixin/-/blob/master/RUNBOOK.md#certmanagercertexpirysoon"
                  "summary" = "The cert `{{ $labels.name }}` is {{ $value | humanizeDuration }} from expiry, it should have renewed over a week ago."
                }
                "expr" = "avg by (name, namespace)(certmanager_certificate_expiration_timestamp_seconds - time()) <= 172800 and on(name) (certmanager_certificate_expiration_timestamp_seconds{name!~'${join("|", local.short_lived_certs)}'})"
                "for" = "1h"
                "labels" = {
                  "severity" = (local.alert_severity_critical != null ? local.alert_severity_critical : "")
                }
              },{
                "alert" = "CertificateExpired"
                "annotations" = {
                  "description" = "The certificate `{{ $labels.name }}` has expired. Clients using endpoints that this cert protects will start to fail."
                  "summary" = "Cert `{{ $labels.name }}` has expired."
                }
                "expr" = "avg by (name, namespace)(time() - certmanager_certificate_expiration_timestamp_seconds) >= 0"
                "for" = "10m"
                "labels" = {
                  "severity" = (local.alert_severity_critical != null ? local.alert_severity_critical : "")
                }
              },{
                "alert" = "CertManagerCertNotReady"
                "expr" = <<-EOF
                  max by (name, exported_namespace, namespace, condition) (
                    certmanager_certificate_ready_status{condition!="True"} == 1
                  )
                EOF
                "for" = "10m"
                "labels" = {
                  "severity" = (local.alert_severity_critical != null ? local.alert_severity_critical : "")
                }
                "annotations" = {
                  "summary" = "The cert `{{ $labels.name }}` is not ready to serve traffic."
                  "description" = "This certificate has not been ready to serve traffic for at least 10m. If the cert is being renewed or there is another valid cert, the ingress controller _may_ be able to serve that instead."
                  "runbook_url" = "https://gitlab.com/uneeq-oss/cert-manager-mixin/-/blob/master/RUNBOOK.md#certmanagercertnotready"
                }
              },{
                "alert" = "CertManagerHittingRateLimits"
                "expr" = <<-EOF
                  sum by (host) (
                    rate(certmanager_http_acme_client_request_count{status="429"}[5m])
                  ) > 0
                EOF
                "for" = "5m"
                "labels" = {
                  "severity" = (local.alert_severity_critical != null ? local.alert_severity_critical : "")
                }
                "annotations" = {
                  "summary" = "Cert manager hitting LetsEncrypt rate limits."
                  "description" = "Depending on the rate limit, cert-manager may be unable to generate certificates for up to a week."
                  "runbook_url" = "https://gitlab.com/uneeq-oss/cert-manager-mixin/-/blob/master/RUNBOOK.md#certmanagerhittingratelimits"
                }
              }
          ]
        }
      ]
    }
  }
}
