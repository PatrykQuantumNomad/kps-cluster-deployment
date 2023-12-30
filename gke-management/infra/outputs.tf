/**
 * Outputs for GKE cluster management.
 *
 * Copyright 2023 Translucent Computing Inc.
 */

output "kubert_ingress_namespace" {
  description = "Kubert Namespace where Ingress tools are deployed."
  value = var.kubert_ingress_namespace
}

output "storageclass_standard_retain_immediate" {
  value       = var.gke_storageclass_standard_retain_immediate
  description = "Storage class with pd-standard and retain police with immediate volume binding"
}
output "storageclass_standard_retain_wait" {
  value       = var.gke_storageclass_standard_retain_wait
  description = "Storage class with pd-standard and retain police with wait for first consumer volume binding"
}
output "storageclass_standard_delete_immediate" {
  value       = var.gke_storageclass_standard_delete_immediate
  description = "Storage class with pd-standard and delete police with immediate volume binding"
}
output "storageclass_standard_delete_wait" {
  value       = var.gke_storageclass_standard_delete_wait
  description = "Storage class with pd-standard and delete police with wait for first consumer volume binding"
}
