/**
 * Outputs for Certs deployment.
 *
 * Copyright 2023 Translucent Computing Inc.
 */

output "letsencrypt_cluster_issuer_prod" {
  value       = var.cluster_issuer_letsencrypt_prod_name
  description = "Name of ClusterIssuer that use Let's Encrypt prod URL"
}

output "letsencrypt_cluster_issuer_stage" {
  value       = var.cluster_issuer_letsencrypt_stage_name
  description = "Name of ClusterIssuer that use Let's Encrypt stage URL"
}

output "self_signed_cluster_issuer" {
  value       = var.cluster_issuer_selfsigned_name
  description = "Name of Self-signed ClusterIssuer"
}
