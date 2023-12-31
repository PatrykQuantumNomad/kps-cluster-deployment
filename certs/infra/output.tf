/**
 * Outputs for Certs deployment.
 *
 * Copyright 2023 Translucent Computing Inc.
 */

output "cluster_issuer" {
  value       = var.cluster_issuer_letsencrypt_name
  description = "Name of ClusterIssuer"
}

output "self_signed_cluster_issuer" {
  value       = var.cluster_issuer_selfsigned_name
  description = "Name of Self-signed ClusterIssuer"
}
