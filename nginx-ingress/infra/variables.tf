/**
 * Variables for Nginx Ingress Controller.
 *
 * Copyright 2023 Translucent Computing Inc.
 */

variable "impersonate_account" {
  type        = string
  description = "The service account that TF used for Google provider."
}

variable "environment" {
  description = "The deployment environment."
  type        = string
}

variable "project_id" {
  description = "Project ID."
  type        = string
}

variable "cluster_name" {
  description = "Cluster name."
  type        = string
}

variable "cluster_location" {
  description = "Cluster zone or region."
  type        = string
}

variable "data_gke_man_bucket" {
  description = "TF state GCS bucket for GKE management"
  type        = string
}

variable "data_gke_man_bucket_prefix" {
  description = "Folder for the GCS bucket for GKE management"
  type        = string
}

variable "data_prom_stack_bucket" {
  description = "TF state GCS bucket for Prom Stack deployment."
  type        = string
}

variable "data_prom_stack_bucket_prefix" {
  description = "Folder for the GCS bucket for Prom Stack deployment."
  type        = string
}

variable "chart_version" {
  description = "Helm chart version to deploy."
  type        = string
}

variable "chart_release_name" {
  type        = string
  description = "Helm chart release name"
}

variable "resources" {
  type = object({
    requests = object({
      cpu    = string
      memory = string
    })
    limits = object({
      cpu    = string
      memory = string
    })
  })
  description = "Compute Resources required by the container. CPU/RAM requests/limits"
}

variable "backend_resources" {
  type = object({
    requests = object({
      cpu    = string
      memory = string
    })
    limits = object({
      cpu    = string
      memory = string
    })
  })
  description = "Compute Resources required by the container. CPU/RAM requests/limits"
}

variable "maxmind_license_key_secrete_name" {
  type        = string
  description = "GCP secret manager name of the MaxMind license key"
}

variable "data_vpc_bucket" {
  description = "The GCS bucket where the VPC configuration is stored."
  type        = string
}

variable "data_vpc_bucket_prefix" {
  description = "The GCS bucket prefix where the VPC configuration is stored."
  type        = string
}

variable "ingress_class_resource_name" {
  description = "Name of the ingress class resource to be used with Ingress manifest."
  type        = string
}

variable "ingress_class_resource_controller_class" {
  description = "Controller class for the ingress class resource."
  type        = string
}

variable "enable_metrics" {
  description = "Flag to metrics resource creation"
  type        = bool
  default     = false
}
