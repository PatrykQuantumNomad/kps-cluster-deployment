/**
 * Outputs for Nginx Ingress Controller.
 *
 * Copyright 2023 Translucent Computing Inc.
 */

output "ingress_class_name" {
  description = "IngressClass name for deployed Nginx ingress controller."
  value       = var.ingress_class_resource_name
}
