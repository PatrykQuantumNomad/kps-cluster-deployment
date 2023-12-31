# TERRAGRUNT CONFIGURATION
#
# Configuration for the prod environment.
#
# Copyright 2023 Translucent Computing Inc.


# Include configurations that are common used across multiple environments.
include "root" {
  path = find_in_parent_folders()
}

# Include the infra
terraform {
  source = "${get_terragrunt_dir()}/../../infra"
}

locals {
  # Automatically load environment-level variables
  environment_vars = read_terragrunt_config(find_in_parent_folders("env.hcl"))

  # Unpack variables for easy access
  project_id       = local.environment_vars.locals.project_id
  region           = local.environment_vars.locals.region
  short_region     = local.environment_vars.locals.short_region
  zone1            = local.environment_vars.locals.zone1
  service_account  = local.environment_vars.locals.service_account

  # This will get the directory name 'stage'
  environment = basename(path_relative_to_include())
}

# Inputs for infra
inputs = {
  environment         = local.environment
  project_id          = local.project_id
  region              = local.region
  short_region        = local.short_region
  impersonate_account = local.service_account
  cluster_name        = "tc-tekstack-kps-${local.environment}-cluster"
  cluster_location    = local.zone1

  # TF state for GKE management
  data_gke_man_bucket        = "tc-tekstack-kps-terraform-state-bucket"
  data_gke_man_bucket_prefix = "gke/management/${local.environment}"

  # TF state for External DNS
  data_external_dns_bucket        = "tc-tekstack-kps-terraform-state-bucket"
  data_external_dns_bucket_prefix = "gke/ingress/external_dns/${local.environment}"

  acme_email = "devops-crew@translucentcomputing.com"

  cluster_issuer_selfsigned_name        = "selfsigned-cluster-issuer"
  cluster_issuer_letsencrypt_stage_name = "letsencrypt-staging"
  cluster_issuer_letsencrypt_stage_url  = "https://acme-staging-v02.api.letsencrypt.org/directory"
  cluster_issuer_letsencrypt_prod_name  = "letsencrypt-production"
  cluster_issuer_letsencrypt_prod_url   = "https://acme-v02.api.letsencrypt.org/directory"

}
