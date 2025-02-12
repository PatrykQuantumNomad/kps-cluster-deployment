/**
 * Variables for GKE cluster management.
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

variable "data_vault_bucket" {
  description = "TF state GCS bucket for Vault deployment."
  type        = string
}

variable "data_vault_bucket_prefix" {
  description = "Folder for the GCS bucket for Vault deployment."
  type        = string
}

## Namespaces

variable "kubert_sso_namespace" {
  description = "Kubert namespace that contains the SSO tools"
  type        = string
}

variable "kubert_observability_namespace" {
  description = "Kubert namespace that contains the observability tools"
  type        = string
}

variable "observability_namespace_selector_key" {
  type        = string
  description = "Observability key for match labels used for namespace selector"
}

variable "observability_namespace_selector_value" {
  type        = string
  description = "Observability value for match labels used for namespace selector"
}

variable "kubert_assistant_namespace" {
  description = "Kubert namespace that contains the assistant tools"
  type        = string
}

variable "kubert_langflow_namespace" {
  description = "Kubert namespace that contains the LangFlow deployment"
  type        = string
}
