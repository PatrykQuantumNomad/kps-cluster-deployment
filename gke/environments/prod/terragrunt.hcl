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
  zone2            = local.environment_vars.locals.zone2

  # This will get the directory name 'stage'
  environment = basename(path_relative_to_include())
}

# Inputs for infra
inputs = {
  environment         = local.environment
  project_id          = local.project_id
  region              = local.region
  short_region        = local.short_region

  # VPC TF state config
  data_vpc_bucket        = "tc-tekstack-kps-terraform-state-bucket"
  data_vpc_bucket_prefix = "vpc/${local.environment}"

  # KMS TF state config
  data_kms_bucket        = "tc-tekstack-kps-terraform-state-bucket"
  data_kms_bucket_prefix = "kms/${local.environment}"

  # Atlantis TF state config
  data_atlantis_bucket        = "tc-tekstack-kps-terraform-state-bucket"
  data_atlantis_bucket_prefix = "atlantis/prod" # use prod atlantis for deployments

  # Bastion Host TF state config
  data_bastion_bucket         = "tc-tekstack-kps-terraform-state-bucket"
  data_bastion_bucket_prefix  = "bastion/prod"

  # Multi-zonal deployment
  location            = local.zone1 # Deploy the master in a zone
  node_locations      = [local.zone2] # Single zone for stage

  # Cluster properties
  cluster_name               = "tc-tekstack-kps-${local.environment}-cluster"
  max_pods_per_node          = 100
  gke_usage_metering_dataset = "dev_gke_cluster_metering"
  deletion_protection        = false
  cluster_network_config = {
    master_cidr_block   = "172.16.0.32/28" # Default CDIR range for GKE master
    pods_cidr_name      = "gke-pods"
    services_cidr_name  = "gke-services"
    master_authorized_cidr_blocks = {}
  }

  # Node pools
  node_pools = {
    "tc-tekstack-kps-common-np" = {
      gke_version        = "1.27.3-gke.100"
      machine_type       = "e2-standard-4"
      disk_size_gb       = "100"
      disk_type          = "pd-standard"
      image_type         = "UBUNTU_CONTAINERD"
      preemptible        = true
      initial_node_count = 3
      min_node_count     = 1
      max_node_count     = 16
      node_selector      = {"node"="common"}
      node_locations     = [local.zone1,local.zone2]
    }
  }

  enable_backup_agent        = true
  # Create test backup for staging to backup all namespaces.
  backup_plans = {
    "backup-all-${local.environment}" = {
        description = "Backing up all the resources in the cluster."
        region   = local.region
        schedule = "0 0 * * 1,4"  # At 00:00 on Monday (1) and Thursday (4)
        retention_policy_days = 4
        retention_policy_lock = false
        include_volume_data = true
        include_secrets = true
      }
  }

  # define maintenance window
  maintenance_config =  {
    start_time = "2023-12-28T05:00:00Z" # UTC-5
    end_time = "2023-12-28T17:00:00Z" # 12h in length
    recurrence = "FREQ=WEEKLY;BYDAY=SA" # Only Saturday
  }
}
