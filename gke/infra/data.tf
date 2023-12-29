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

# Retrieve KMS from TF state
data "terraform_remote_state" "atlantis" {
  backend = "gcs"
  config = {
    bucket = var.data_atlantis_bucket
    prefix = var.data_atlantis_bucket_prefix
  }
}

# Get project details
data "google_project" "project" {}

# Generates an IAM policy document that may be referenced by and applied to other Google Cloud Platform IAM resources
data "google_iam_policy" "default" {

  # Allow GKE to access the KMS
  binding {
    role = "roles/cloudkms.cryptoKeyEncrypterDecrypter"

    members = [
      "serviceAccount:service-${data.google_project.project.number}@container-engine-robot.iam.gserviceaccount.com"
    ]
  }

  # Add default GKE Service agent role
  binding {
    role = "roles/container.serviceAgent"

    members = [
      "serviceAccount:service-${data.google_project.project.number}@container-engine-robot.iam.gserviceaccount.com"
    ]
  }

}
