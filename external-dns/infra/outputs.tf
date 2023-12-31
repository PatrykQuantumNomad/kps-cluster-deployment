/**
 * Outputs for External DNS.
 *
 * Copyright 2023 Translucent Computing Inc.
 */

output "dns_secret_name" {
  description = "Name of Kubernetes secret where Google SA is stored that allows access to Cloud DNS"
  value       = kubernetes_secret.sa.metadata[0].name
}

output "dns_secret_key_name" {
  description = "Name of Kubernetes secret key name where Google SA is stored that allows access to Cloud DNS"
  value       = local.external_dns_secert_key_name
}
