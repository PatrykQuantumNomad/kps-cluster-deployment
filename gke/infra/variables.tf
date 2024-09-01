/**
 * Variables for GKE cluster deployment.
 *
 * Copyright 2023 Translucent Computing Inc.
 */

variable "environment" {
  description = "The deployment environment."
  type        = string
}

variable "project_id" {
  description = "Project ID."
  type        = string
}

variable "location" {
  description = "Cluster zone or region."
  type        = string
}

variable "region" {
  description = "The primary region for a subnet."
  type        = string
}

variable "short_region" {
  description = "The short name version of the primary region."
  type        = string
}

variable "node_locations" {
  description = "Zones in which the cluster's nodes are located."
  type        = list(string)
  default     = []
  nullable    = false
}

variable "cluster_name" {
  description = "Cluster name."
  type        = string
}

variable "cluster_network_config" {
  description = "Cluster network configuration."
  type = object({
    pods_cidr_name                = string
    services_cidr_name            = string
    master_authorized_cidr_blocks = map(string)
    master_ipv4_cidr_block        = string
  })
}

variable "data_vpc_bucket" {
  description = "The GCS bucket where the VPC configuration is stored."
  type        = string
}

variable "data_vpc_bucket_prefix" {
  description = "The GCS bucket prefix where the VPC configuration is stored."
  type        = string
}

variable "data_bastion_bucket" {
  description = "The GCS bucket where the Bastion host configuration is stored."
  type        = string
}

variable "data_bastion_bucket_prefix" {
  description = "The GCS bucket prefix where the Bastion host configuration is stored."
  type        = string
}

variable "data_kms_bucket" {
  description = "The GCS bucket where the KMS configuration is stored."
  type        = string
}

variable "data_kms_bucket_prefix" {
  description = "The GCS bucket prefix where the KMS configuration is stored."
  type        = string
}

variable "data_atlantis_bucket" {
  description = "The GCS bucket where the Atlantis configuration is stored."
  type        = string
}

variable "data_atlantis_bucket_prefix" {
  description = "The GCS bucket prefix where the Atlantis configuration is stored."
  type        = string
}

variable "max_pods_per_node" {
  description = "Maximum number of pods per node in this cluster."
  type        = number
}

variable "gke_usage_metering_dataset" {
  description = "GKE usage metering tracks information about the resource requests and actual resource usage of your cluster's workloads."
  type        = string
}

variable "deletion_protection" {
  description = "Whether or not to allow Terraform to destroy the cluster. Unless this field is set to false in Terraform state, a terraform destroy or terraform apply that would delete the cluster will fail."
  type        = bool
  default     = true
  nullable    = false
}

variable "enable_backup_agent" {
  description = "Enable backup ups fro the cluster."

}

variable "backup_plans" {
  description = "Cluster backup plans."
  type = map(object({
      region                            = string
      applications                      = optional(map(list(string)))
      encryption_key                    = optional(string)
      include_secrets                   = optional(bool, true)
      include_volume_data               = optional(bool, true)
      namespaces                        = optional(list(string))
      schedule                          = optional(string)
      retention_policy_days             = optional(number)
      retention_policy_lock             = optional(bool, false)
      retention_policy_delete_lock_days = optional(number)
      description                       = string
  }))
  default = {}
}

variable "maintenance_config" {
  description = "Maintenance window configuration"
  type = object({
      start_time = string
      end_time   = string
      recurrence = string
    })
}

variable "node_pools" {
  description = "GKE node pools configuration."
  type = map(object({
    gke_version        = string
    machine_type       = string
    image_type         = string
    disk_size_gb       = number
    disk_type          = string
    preemptible        = optional(bool)
    spot               = optional(bool)
    initial_node_count = number
    min_node_count     = number
    max_node_count     = number
    node_selector      = optional(map(string))
    node_locations     = list(string)
    location_policy    = optional(string)
    guest_accelerator = optional(object({
      type = string
      count = number
      gpu_driver = object({
        version = string
      })
      gpu_sharing_config = object({
        gpu_sharing_strategy = string
        max_shared_clients_per_gpu = number
      })
    }))
  }))
}
