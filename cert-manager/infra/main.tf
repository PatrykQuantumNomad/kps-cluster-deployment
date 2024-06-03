/**
 * Main resources for Cert Manager.
 *
 * Copyright 2023 Translucent Computing Inc.
 */

locals {
  namespace = data.terraform_remote_state.gke_man.outputs.kubert_ingress_namespace
  short_lived_certs = ["linkerd-identity-issuer"]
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

# Create Prometheus rule alerts
resource "kubernetes_manifest" "prometheus_cert_manager_alert_rules" {
  depends_on = [helm_release.cert_manager]
  manifest = {
    "apiVersion" = "monitoring.coreos.com/v1"
    "kind" = "PrometheusRule"
    "metadata" = {
      "labels" = {
        "${data.terraform_remote_state.prom_stack.outputs.prometheus_selector_key}" = "${data.terraform_remote_state.prom_stack.outputs.prometheus_selector_value}"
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
                  "severity" = "${data.terraform_remote_state.prom_stack.outputs.alert_severity_critical}"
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
                "expr" = "avg by (name, namespace)(certmanager_certificate_expiration_timestamp_seconds - time()) <= 1209600"
                "for" = "24h"
                "labels" = {
                  "severity" = "${data.terraform_remote_state.prom_stack.outputs.alert_severity_info}"
                }
              },{
                "alert" = "CertificateExpiresWithin1Week"
                "annotations" = {
                  "description" = "The domain that this cert covers will be unavailable after {{ $value | humanizeDuration }}. Clients using endpoints that this cert protects will start to fail in {{ $value | humanizeDuration }}."
                  "runbook_url" = "https://gitlab.com/uneeq-oss/cert-manager-mixin/-/blob/master/RUNBOOK.md#certmanagercertexpirysoon"
                  "summary" = "The cert `{{ $labels.name }}` is {{ $value | humanizeDuration }} from expiry, it should have renewed over a week ago."
                }
                "expr" = "avg by (name, namespace)(certmanager_certificate_expiration_timestamp_seconds - time()) <= 604800"
                "for" = "12h"
                "labels" = {
                  "severity" = "${data.terraform_remote_state.prom_stack.outputs.alert_severity_warning}"
                }
              },{
                "alert" = "CertificateExpiresWithin2Days"
                "annotations" = {
                  "description" = "The domain that this cert covers will be unavailable after {{ $value | humanizeDuration }}. Clients using endpoints that this cert protects will start to fail in {{ $value | humanizeDuration }}."
                  "runbook_url" = "https://gitlab.com/uneeq-oss/cert-manager-mixin/-/blob/master/RUNBOOK.md#certmanagercertexpirysoon"
                  "summary" = "The cert `{{ $labels.name }}` is {{ $value | humanizeDuration }} from expiry, it should have renewed over a week ago."
                }
                "expr" = "avg by (name, namespace)(certmanager_certificate_expiration_timestamp_seconds - time()) <= 172800 and on(name) (certmanager_certificate_expiration_timestamp_seconds{job='cert-manager', name!~'${join("|", local.short_lived_certs)}'})"
                "for" = "1h"
                "labels" = {
                  "severity" = "${data.terraform_remote_state.prom_stack.outputs.alert_severity_critical}"
                }
              },{
                "alert" = "ShortLivedCertificateExpired"
                "annotations" = {
                  "description" = "The certificate `{{ $labels.name }}` has expired. Clients using endpoints that this cert protects will start to fail."
                  "runbook_url" = "https://gitlab.com/uneeq-oss/cert-manager-mixin/-/blob/master/RUNBOOK.md#shortlivedcertificateexpired"
                  "summary" = "The short-lived cert `{{ $labels.name }}` has expired."
                }
                "expr" = "avg by (name, namespace)(time() - certmanager_certificate_expiration_timestamp_seconds{job='cert-manager', name=~'${join("|", local.short_lived_certs)}'}) >= 0"
                "for" = "10m"
                "labels" = {
                  "severity" = "${data.terraform_remote_state.prom_stack.outputs.alert_severity_critical}"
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
                  "severity" = "${data.terraform_remote_state.prom_stack.outputs.alert_severity_critical}"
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
                  "severity" = "${data.terraform_remote_state.prom_stack.outputs.alert_severity_critical}"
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

