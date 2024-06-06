# TERRAGRUNT CONFIGURATION
#
# Configuration for the stage environment.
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

  # Vault TF state config
  data_vault_bucket          = "tc-tekstack-kps-terraform-state-bucket"
  data_vault_bucket_prefix = "gke/security/vault/${local.environment}"

  # Storage class
  gke_storageclass_standard_retain_immediate = "kubert-standard-retain-immediate"
  gke_storageclass_standard_retain_wait      = "kubert-standard-retain-wait"
  gke_storageclass_standard_delete_immediate = "kubert-standard-delete-immediate"
  gke_storageclass_standard_delete_wait      = "kubert-standard-delete-wait"

  # Namespaces
  kubert_ingress_namespace       = "kubert-ingress"
  kubert_security_namespace      = "kubert-security"
  kubert_sso_namespace           = "kubert-sso"
  kubert_observability_namespace = "kubert-observability"
  kubert_assistant_namespace     = "kubert-assistant"

  observability_namespace_selector_key   = "observability"
  observability_namespace_selector_value = "enabled"
}
