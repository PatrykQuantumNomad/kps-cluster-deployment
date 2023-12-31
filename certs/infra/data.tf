/**
 * Data resources for Certs deployment.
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

# Retrieve GKE Management from TF state
data "terraform_remote_state" "gke_man" {
  backend = "gcs"
  config = {
    bucket = var.data_gke_man_bucket
    prefix = var.data_gke_man_bucket_prefix
  }
}

# Retrieve External DNS from TF state
data "terraform_remote_state" "external_dns" {
  backend = "gcs"
  config = {
    bucket = var.data_external_dns_bucket
    prefix = var.data_external_dns_bucket_prefix
  }
}
