/**
 * Outputs for GKE cluster node pool module.
 *
 * Copyright 2023 Translucent Computing Inc.
 */

output "id" {
  description = "Fully qualified nodepool id."
  value       = google_container_node_pool.nodepool.id
}

output "name" {
  description = "Nodepool name."
  value       = google_container_node_pool.nodepool.name
}

output "service_account_email" {
  description = "Service account email."
  value       = local.service_account_email
}

output "service_account_iam_email" {
  description = "Service account email."
  value = format(
    "serviceAccount:%s",
    local.service_account_email == null ? "" : local.service_account_email
  )
}

output "labels" {
  description = "Kubernetes node labels can be used in node selectors to control how workloads are scheduled to your nodes."
  value =  google_container_node_pool.nodepool.node_config.0.labels
}
