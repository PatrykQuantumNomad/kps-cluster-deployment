/**
 * Main resources for GKE cluster deployment.
 *
 * Copyright 2023 Translucent Computing Inc.
 */

# Update policies to allow GKE SA to access KMS
resource "google_kms_key_ring_iam_member" "kms" {
  key_ring_id = data.terraform_remote_state.kms.outputs.keyring.id
  role        = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member      = "serviceAccount:service-${data.google_project.project.number}@container-engine-robot.iam.gserviceaccount.com"
}

# Create GKE cluster
module "cluster" {
  source          = "../../../../../../modules/gke_cluster_standard"
  project_id      = var.project_id
  name            = var.cluster_name
  description     = "Terraform managed KPS ${var.environment} GKE cluster"
  labels          = {"project"="kps", "environment"="${var.environment}"}
  location        = var.location
  node_locations  = var.node_locations
  release_channel = "REGULAR" # Multiple per month upgrade cadence;

  max_pods_per_node = var.max_pods_per_node

  vpc_config = {
    network                  = data.terraform_remote_state.vpc.outputs.vpc_id
    subnetwork               = data.terraform_remote_state.vpc.outputs.vpc_subnet_ids["${var.region}/tc-tekstack-kps-${var.short_region}-${var.environment}-subnet"]
    master_ipv4_cidr_block   = var.cluster_network_config.master_ipv4_cidr_block
    secondary_range_names    = {
      pods =  var.cluster_network_config.pods_cidr_name
      services =  var.cluster_network_config.services_cidr_name
    }
    master_authorized_ranges = merge({
      "atlantis-vm" = format("%s/32", data.terraform_remote_state.atlantis.outputs.atlantis_vm_details["ip_address"])
      "bastion-vm" = format("%s/32", data.terraform_remote_state.bastion.outputs.bastion_ip)
    },
    var.cluster_network_config.master_authorized_cidr_blocks
    )
    stack_type               = "IPV4"
  }

  private_cluster_config = {
    enable_private_endpoint = true
    master_global_access    = true
  }

  enable_features = {
    workload_identity        = true
    binary_authorization     = false
    cost_management          = true
    dataplane_v2             = false # only for regional clusters
    fqdn_network_policy      = false # only supported for dataplane_v2
    network_policy           = true
    gateway_api              = true
    image_streaming          = false
    intranode_visibility     = true
    vertical_pod_autoscaling = true
    l4_ilb_subsetting        = true
    identity_service_config  = true

    resource_usage_export = {
      dataset = var.gke_usage_metering_dataset
      enable_network_egress_metering = true
      enable_resource_consumption_metering = true
    }

    database_encryption = {
      state = "ENCRYPTED"
      key_name = data.terraform_remote_state.kms.outputs.key_ids["tc-tekstack-na-ne2-gke-encrypt-key"]
    }
  }

  enable_addons = {
    cloudrun                       = false
    config_connector               = false
    dns_cache                      = true
    gce_persistent_disk_csi_driver = true
    gcp_filestore_csi_driver       = true
    gcs_fuse_csi_driver            = false
    horizontal_pod_autoscaling     = true
    http_load_balancing            = true
    istio                          = null
    network_policy                 = true
  }

  backup_configs = {
    enable_backup_agent = var.enable_backup_agent
    backup_plans = var.backup_plans
  }

  maintenance_config = {
    recurring_window = var.maintenance_config
  }

  logging_config = {
    enable_system_logs             = true
    enable_workloads_logs          = true
    enable_api_server_logs         = true
    enable_controller_manager_logs = true
    enable_scheduler_logs          = true
  }

  monitoring_config = {
    enable_system_metrics             = true
    enable_api_server_metrics         = true
    enable_controller_manager_metrics = true
    enable_scheduler_metrics          = true
    enable_daemonset_metrics          = false
    enable_deployment_metrics         = false
    enable_hpa_metrics                = false
    enable_statefulset_metrics        = false
    enable_storage_metrics            = false
    enable_managed_prometheus         = false
  }

  deletion_protection = var.deletion_protection
}

# Create nodepools for GKE, since default pool is deleted.
module "nodepools" {
  for_each = var.node_pools

  source         = "../../../../../../modules/gke_nodepool"
  project_id     = var.project_id
  cluster_name   = module.cluster.name
  location       = var.location
  node_locations = each.value.node_locations
  name           = each.key
  labels         = merge({"project"="kps", "environment"="${var.environment}"}, each.value.node_selector)
  gke_version    = each.value.gke_version

  node_count = {
    initial = each.value.initial_node_count
  }
  nodepool_config = {
    autoscaling = {
      min_node_count = each.value.min_node_count
      max_node_count = each.value.max_node_count
      location_policy = each.value.location_policy
    }
    management = {
      auto_repair  = true
      auto_upgrade = true
    }

    upgrade_settings = {
      max_surge = 1
      max_unavailable = 0
    }

    metadata = {
      disable-legacy-endpoints = true
    }
  }

  node_config = {
    machine_type      = each.value.machine_type
    disk_size_gb      = each.value.disk_size_gb
    disk_type         = each.value.disk_type
    image_type        = each.value.image_type
    preemptible       = each.value.preemptible
    spot              = each.value.spot
    guest_accelerator = each.value.guest_accelerator

    shielded_instance_config = {
      enable_integrity_monitoring = true
      enable_secure_boot          = true
    }
  }

  service_account = {
    create = true
  }

  tags = ["kps-node"]
}

module "firewall" {
  source     = "../../../../../../modules/net_vpc_firewall"
  project_id = var.project_id
  network    = data.terraform_remote_state.vpc.outputs.vpc_id
  default_rules_config = {
    disabled = true
  }
  ingress_rules = {
    # implicit allow action
    allow-gke-control-plane = {
      description = "Allow control plane access to pods."
      targets     = ["kps-node"]
      source_ranges = [var.cluster_network_config.master_ipv4_cidr_block]
      rules = [{
        protocol = "tcp"
        ports    = [15017, 9443, 8443, 8089, 10250]
      }]
    }
  }
}

module "firewall_ssh" {
  source     = "../../../../../../modules/net_vpc_firewall"
  project_id = var.project_id
  network    = data.terraform_remote_state.vpc.outputs.vpc_id
  default_rules_config = {
    disabled = true
  }
  ingress_rules = {
    # implicit allow action
    allow-ssh-ingress-from-iap = {
      description = "Allow ssh access to nodes from IAP."
      source_ranges = ["35.235.240.0/20"]
      rules = [{
        protocol = "tcp"
        ports    = [22, 3389]
      }]
    }
  }
}
