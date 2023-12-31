
/**
 * Variables for Certs deployment.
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

variable "data_external_dns_bucket" {
  description = "TF state GCS bucket for External DNS"
  type        = string
}

variable "data_external_dns_bucket_prefix" {
  description = "Folder for the GCS bucket for External DNS"
  type        = string
}

variable "cluster_issuer_selfsigned_name" {
  type        = string
  description = "Name of the selfsigned clusterissuer"
}

variable "cluster_issuer_letsencrypt_prod_name" {
  type        = string
  description = "Name of the Let's Encrypt clusterissuer used with prod URL"
}

variable "cluster_issuer_letsencrypt_prod_url" {
  type        = string
  description = "Name of the Let's Encrypt prod URL"
}

variable "cluster_issuer_letsencrypt_stage_name" {
  type        = string
  description = "Name of the Let's Encrypt clusterissuer used with stage URL"
}

variable "cluster_issuer_letsencrypt_stage_url" {
  type        = string
  description = "Name of the Let's Encrypt stage URL"
}

variable "acme_email" {
  description = "Email used by Let's Encrypt"
  type        = string
}
