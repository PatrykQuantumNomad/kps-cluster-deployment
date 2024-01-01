/**
 * Outputs for GKE cluster deployment.
 *
 * Copyright 2023 Translucent Computing Inc.
 */

output "id" {
  description = "Fully qualified cluster id."
  value       = module.cluster.id
}

output "name" {
  description = "Cluster name."
  value       = module.cluster.name
}

output "self_link" {
  description = "Cluster self link."
  sensitive   = true
  value       = module.cluster.self_link
}

output "location" {
  description = "Cluster location."
  value       =  module.cluster.location
}

output "workload_identity_pool" {
  description = "Workload identity pool."
  value       =  module.cluster.workload_identity_pool
}

output "node_pools" {
  description = "Node pools created in the cluster"
  value = {
    for k, v in module.nodepools : k => {
        "id"=v.id
        "labels"=v.labels
      }
  }
}

output "get_credentials" {
  description = "GKE get-credentials command"
  value       = format("gcloud container clusters get-credentials --project %s --zone %s --internal-ip %s", var.project_id, var.location, module.cluster.name)
}
