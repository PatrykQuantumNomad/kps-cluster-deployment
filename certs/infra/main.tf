/**
 * Main rsources for Certs deployment.
 *
 * Copyright 2023 Translucent Computing Inc.
 */

# Create selfsigned cluster issuer
resource "kubernetes_manifest" "selfsigned_cluster_issuer" {
  manifest = {
    "apiVersion" = "cert-manager.io/v1"
    "kind" = "ClusterIssuer"
    "metadata" = {
      "name" = var.cluster_issuer_selfsigned_name
      "namespace" = data.terraform_remote_state.gke_man.outputs.kubert_ingress_namespace
    }
    "spec" = {
      "selfSigned" = {}
    }
  }
}

# Create letsencrypt prod cluster issuer
resource "kubernetes_manifest" "letsencrypt_prod_cluster_issuer" {
  manifest = {
    "apiVersion" = "cert-manager.io/v1"
    "kind" = "ClusterIssuer"
    "metadata" = {
      "name" = var.cluster_issuer_letsencrypt_prod_name
      "namespace" = data.terraform_remote_state.gke_man.outputs.kubert_ingress_namespace
    }
    "spec" = {
      "acme" = {
        "server" = var.cluster_issuer_letsencrypt_prod_url
        "email" = var.acme_email
        "privateKeySecretRef" = {
            "name": var.cluster_issuer_letsencrypt_prod_name
        }
        "solvers" = [
            {
              "dns01" = {
                "cloudDNS" = {
                    "project" = var.project_id
                    "serviceAccountSecretRef" = {
                        "name" = data.terraform_remote_state.external_dns.outputs.dns_secret_name
                        "key" = data.terraform_remote_state.external_dns.outputs.dns_secret_key_name
                    }
                }
              }
            }
        ]
      }
    }
  }
}

# Create letsencrypt stage cluster issuer
resource "kubernetes_manifest" "letsencrypt_stage_cluster_issuer" {
  manifest = {
    "apiVersion" = "cert-manager.io/v1"
    "kind" = "ClusterIssuer"
    "metadata" = {
      "name" = var.cluster_issuer_letsencrypt_stage_name
      "namespace" = data.terraform_remote_state.gke_man.outputs.kubert_ingress_namespace
    }
    "spec" = {
      "acme" = {
        "server" = var.cluster_issuer_letsencrypt_stage_url
        "email" = var.acme_email
        "privateKeySecretRef" = {
            "name": var.cluster_issuer_letsencrypt_stage_name
        }
        "solvers" = [
            {
              "dns01" = {
                "cloudDNS" = {
                    "project" = var.project_id
                    "serviceAccountSecretRef" = {
                        "name" = data.terraform_remote_state.external_dns.outputs.dns_secret_name
                        "key" = data.terraform_remote_state.external_dns.outputs.dns_secret_key_name
                    }
                }
              }
            }
        ]
      }
    }
  }
}
