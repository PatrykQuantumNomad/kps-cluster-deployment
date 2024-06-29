/**
 * Data resources for GKE cluster management.
 *
 * Copyright 2023 Translucent Computing Inc.
 */


# Retrieve access token
data "google_service_account_access_token" "default" {
  target_service_account = var.impersonate_account
  scopes                 = ["cloud-platform"]
  lifetime               = "300s"
}

data "google_container_cluster" "cluster" {
  project  = var.project_id
  name     = var.cluster_name
  location = var.cluster_location
}

# Retrieve Vault from TF state
data "terraform_remote_state" "vault" {
  backend = "gcs"
  config = {
    bucket = var.data_vault_bucket
    prefix = var.data_vault_bucket_prefix
  }
}
