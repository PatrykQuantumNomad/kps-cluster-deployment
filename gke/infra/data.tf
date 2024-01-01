/**
 * Data resources for GKE cluster deployment.
 *
 * Copyright 2023 Translucent Computing Inc.
 */


# Retrieve VPC from TF state
data "terraform_remote_state" "vpc" {
  backend = "gcs"
  config = {
    bucket = var.data_vpc_bucket
    prefix = var.data_vpc_bucket_prefix
  }
}

# Retrieve KMS from TF state
data "terraform_remote_state" "kms" {
  backend = "gcs"
  config = {
    bucket = var.data_kms_bucket
    prefix = var.data_kms_bucket_prefix
  }
}

# Retrieve Atlantis from TF state
data "terraform_remote_state" "atlantis" {
  backend = "gcs"
  config = {
    bucket = var.data_atlantis_bucket
    prefix = var.data_atlantis_bucket_prefix
  }
}

# Get project details
data "google_project" "project" {}

# Retrieve Bastion Host from TF state
data "terraform_remote_state" "bastion" {
  backend = "gcs"
  config = {
    bucket = var.data_bastion_bucket
    prefix = var.data_bastion_bucket_prefix
  }
}
