# GKE Standard cluster module

This module offers a way to create and manage Google Kubernetes Engine (GKE) [Standard clusters](https://cloud.google.com/kubernetes-engine/docs/concepts/choose-cluster-mode#why-standard). With its sensible default settings based on best practices and authors' experience as Google Cloud practitioners, the module accommodates for many common use cases out-of-the-box, without having to rely on verbose configuration.

> [!IMPORTANT]
> This module should be used together with the [`gke-nodepool`](../gke-nodepool/) module because the default node pool is deleted upon cluster creation and cannot be re-created.

## Example

### GKE Standard cluster

This example shows how to [create a zonal GKE cluster in Standard mode](https://cloud.google.com/kubernetes-engine/docs/how-to/creating-a-zonal-cluster).

```hcl
module "cluster-1" {
  source     = "../modules/gke_cluster_standard"
  project_id = "myproject"
  name       = "cluster-1"
  location   = "europe-west1-b"
  vpc_config = {
    network    = var.vpc.self_link
    subnetwork = var.subnet.self_link
    secondary_range_names = {
      pods     = "pods"
      services = "services"
    }
    master_authorized_ranges = {
      internal-vms = "10.0.0.0/8"
    }
    master_ipv4_cidr_block = "192.168.0.0/28"
  }
  max_pods_per_node = 32
  private_cluster_config = {
    enable_private_endpoint = true
    master_global_access    = false
  }
  labels = {
    environment = "dev"
  }
}
```

### Enable Dataplane V2

This example shows how to [create a zonal GKE Cluster with Dataplane V2 enabled](https://cloud.google.com/kubernetes-engine/docs/how-to/dataplane-v2).

```hcl
module "cluster-1" {
  source     = "../modules/gke_cluster_standard"
  project_id = "myproject"
  name       = "cluster-dataplane-v2"
  location   = "europe-west1-b"
  vpc_config = {
    network               = var.vpc.self_link
    subnetwork            = var.subnet.self_link
    secondary_range_names = {} # use default names "pods" and "services"
    master_authorized_ranges = {
      internal-vms = "10.0.0.0/8"
    }
    master_ipv4_cidr_block = "192.168.0.0/28"
  }
  private_cluster_config = {
    enable_private_endpoint = true
    master_global_access    = false
  }
  enable_features = {
    dataplane_v2        = true
    fqdn_network_policy = true
    workload_identity   = true
  }
  labels = {
    environment = "dev"
  }
}
```

### Managing GKE logs

This example shows you how to [control which logs are sent from your GKE cluster to Cloud Logging](https://cloud.google.com/stackdriver/docs/solutions/gke/installing). 

When you create a new GKE cluster, [Cloud Operations for GKE](https://cloud.google.com/stackdriver/docs/solutions/gke) integration with Cloud Logging is enabled by default and [System logs](https://cloud.google.com/stackdriver/docs/solutions/gke/managing-logs#what_logs) are collected. You can enable collection of several other [types of logs](https://cloud.google.com/stackdriver/docs/solutions/gke/managing-logs#what_logs). The following example enables collection of *all* optional logs.

```hcl
module "cluster-1" {
  source     = "../modules/gke_cluster_standard"
  project_id = "myproject"
  name       = "cluster-1"
  location   = "europe-west1-b"
  vpc_config = {
    network               = var.vpc.self_link
    subnetwork            = var.subnet.self_link
    secondary_range_names = {}
  }
  logging_config = {
    enable_workloads_logs          = true
    enable_api_server_logs         = true
    enable_scheduler_logs          = true
    enable_controller_manager_logs = true
  }
}
```

### Monitoring configuration

This example shows how to [configure collection of Kubernetes control plane metrics](https://cloud.google.com/stackdriver/docs/solutions/gke/managing-metrics#enable-control-plane-metrics). These metrics are optional and are not collected by default.

```hcl
module "cluster-1" {
  source     = "../modules/gke_cluster_standard"
  project_id = "myproject"
  name       = "cluster-1"
  location   = "europe-west1-b"
  vpc_config = {
    network               = var.vpc.self_link
    subnetwork            = var.subnet.self_link
    secondary_range_names = {} # use default names "pods" and "services"
  }
  monitoring_config = {
    enable_api_server_metrics         = true
    enable_controller_manager_metrics = true
    enable_scheduler_metrics          = true
  }
}
```

The next example shows how to [configure collection of kube state metrics](https://cloud.google.com/stackdriver/docs/solutions/gke/managing-metrics#enable-ksm). These metrics are optional and are not collected by default.

```hcl
module "cluster-1" {
  source     = "../modules/gke_cluster_standard"
  project_id = "myproject"
  name       = "cluster-1"
  location   = "europe-west1-b"
  vpc_config = {
    network               = var.vpc.self_link
    subnetwork            = var.subnet.self_link
    secondary_range_names = {} # use default names "pods" and "services"
  }
  monitoring_config = {
    enable_daemonset_metrics   = true
    enable_deployment_metrics  = true
    enable_hpa_metrics         = true
    enable_pod_metrics         = true
    enable_statefulset_metrics = true
    enable_storage_metrics     = true
    # Kube state metrics collection requires Google Cloud Managed Service for Prometheus,
    # which is enabled by default.
    # enable_managed_prometheus = true  
  }
}
```

The *control plane metrics* and *kube state metrics* collection can be configured in a single `monitoring_config` block.

### Disable GKE logs or metrics collection

> [!WARNING]
> If you've disabled Cloud Logging or Cloud Monitoring, GKE customer support
> is offered on a best-effort basis and might require additional effort
> from your engineering team.

This example shows how to fully disable logs collection on a zonal GKE Standard cluster. This is not recommended.

```hcl
module "cluster-1" {
  source     = "../modules/gke_cluster_standard"
  project_id = "myproject"
  name       = "cluster-1"
  location   = "europe-west1-b"
  vpc_config = {
    network               = var.vpc.self_link
    subnetwork            = var.subnet.self_link
    secondary_range_names = {}
  }
  logging_config = {
    enable_system_logs = false
  }
}
```

The next example shows how to fully disable metrics collection on a zonal GKE Standard cluster. This is not recommended.

```hcl
module "cluster-1" {
  source     = "../modules/gke_cluster_standard"
  project_id = "myproject"
  name       = "cluster-1"
  location   = "europe-west1-b"
  vpc_config = {
    network               = var.vpc.self_link
    subnetwork            = var.subnet.self_link
    secondary_range_names = {}
  }
  monitoring_config = {
    enable_system_metrics     = false
    enable_managed_prometheus = false
  }
}
```

### Cloud DNS

This example shows how to [use Cloud DNS as a Kubernetes DNS provider](https://cloud.google.com/kubernetes-engine/docs/how-to/cloud-dns) for GKE Standard clusters.

```hcl
module "cluster-1" {
  source     = "../modules/gke_cluster_standard"
  project_id = var.project_id
  name       = "cluster-1"
  location   = "europe-west1-b"
  vpc_config = {
    network               = var.vpc.self_link
    subnetwork            = var.subnet.self_link
    secondary_range_names = {}
  }
  enable_features = {
    dns = {
      provider = "CLOUD_DNS"
      scope    = "CLUSTER_SCOPE"
      domain   = "gke.local"
    }
  }
}
```

### Backup for GKE

> [!NOTE]
> Although Backup for GKE can be enabled as an add-on when configuring your GKE clusters, it is a separate service from GKE.

[Backup for GKE](https://cloud.google.com/kubernetes-engine/docs/add-on/backup-for-gke/concepts/backup-for-gke) is a service for backing up and restoring workloads in GKE clusters. It has two components:

* A [Google Cloud API](https://cloud.google.com/kubernetes-engine/docs/add-on/backup-for-gke/reference/rest) that serves as the control plane for the service.
* A GKE add-on (the [Backup for GKE agent](https://cloud.google.com/kubernetes-engine/docs/add-on/backup-for-gke/concepts/backup-for-gke#agent_overview)) that must be enabled in each cluster for which you wish to perform backup and restore operations.

This example shows how to [enable Backup for GKE on a new zonal GKE Standard cluster](https://cloud.google.com/kubernetes-engine/docs/add-on/backup-for-gke/how-to/install#enable_on_a_new_cluster_optional) and [plan a set of backups](https://cloud.google.com/kubernetes-engine/docs/add-on/backup-for-gke/how-to/backup-plan).

```hcl
module "cluster-1" {
  source     = "../modules/gke_cluster_standard"
  project_id = var.project_id
  name       = "cluster-1"
  location   = "europe-west1-b"
  vpc_config = {
    network               = var.vpc.self_link
    subnetwork            = var.subnet.self_link
    secondary_range_names = {}
  }
  backup_configs = {
    enable_backup_agent = true
    backup_plans = {
      "backup-1" = {
        region   = "europe-west2"
        schedule = "0 9 * * 1"
        applications = {
          namespace-1 = ["app-1", "app-2"]
        }
      }
    }
  }
}
```

### Automatic creation of new secondary ranges

You can use `var.vpc_config.secondary_range_blocks` to let GKE create new secondary ranges for the cluster. The example below reserves an available /14 block for pods and a /20 for services.

```hcl
module "cluster-1" {
  source     = "../modules/gke_cluster_standard"
  project_id = var.project_id
  name       = "cluster-1"
  location   = "europe-west1-b"
  vpc_config = {
    network    = var.vpc.self_link
    subnetwork = var.subnet.self_link
    secondary_range_blocks = {
      pods     = ""
      services = "/20" # can be an empty string as well
    }
  }
}
```

<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| backup\_configs | Configuration for Backup for GKE. | <pre>object({<br>    enable_backup_agent = optional(bool, false)<br>    backup_plans = optional(map(object({<br>      region                            = string<br>      applications                      = optional(map(list(string)))<br>      encryption_key                    = optional(string)<br>      include_secrets                   = optional(bool, true)<br>      include_volume_data               = optional(bool, true)<br>      namespaces                        = optional(list(string))<br>      schedule                          = optional(string)<br>      retention_policy_days             = optional(number)<br>      retention_policy_lock             = optional(bool, false)<br>      retention_policy_delete_lock_days = optional(number)<br>      description                       = string<br>    })), {})<br>  })</pre> | `{}` | no |
| cluster\_autoscaling | Enable and configure limits for Node Auto-Provisioning with Cluster Autoscaler. | <pre>object({<br>    autoscaling_profile = optional(string, "BALANCED")<br>    auto_provisioning_defaults = optional(object({<br>      boot_disk_kms_key = optional(string)<br>      disk_size         = optional(number)<br>      disk_type         = optional(string, "pd-standard")<br>      image_type        = optional(string)<br>      oauth_scopes      = optional(list(string))<br>      service_account   = optional(string)<br>      management = optional(object({<br>        auto_repair  = optional(bool, true)<br>        auto_upgrade = optional(bool, true)<br>      }))<br>      shielded_instance_config = optional(object({<br>        integrity_monitoring = optional(bool, true)<br>        secure_boot          = optional(bool, false)<br>      }))<br>      upgrade_settings = optional(object({<br>        blue_green = optional(object({<br>          node_pool_soak_duration = optional(string)<br>          standard_rollout_policy = optional(object({<br>            batch_percentage    = optional(number)<br>            batch_node_count    = optional(number)<br>            batch_soak_duration = optional(string)<br>          }))<br>        }))<br>        surge = optional(object({<br>          max         = optional(number)<br>          unavailable = optional(number)<br>        }))<br>      }))<br>      # add validation rule to ensure only one is present if upgrade settings is defined<br>    }))<br>    cpu_limits = optional(object({<br>      min = number<br>      max = number<br>    }))<br>    mem_limits = optional(object({<br>      min = number<br>      max = number<br>    }))<br>    gpu_resources = optional(list(object({<br>      resource_type = string<br>      min           = number<br>      max           = number<br>    })))<br>  })</pre> | `null` | no |
| deletion\_protection | Whether or not to allow Terraform to destroy the cluster. Unless this field is set to false in Terraform state, a terraform destroy or terraform apply that would delete the cluster will fail. | `bool` | `true` | no |
| description | Cluster description. | `string` | `null` | no |
| enable\_addons | Addons enabled in the cluster (true means enabled). | <pre>object({<br>    cloudrun                       = optional(bool, false)<br>    config_connector               = optional(bool, false)<br>    dns_cache                      = optional(bool, false)<br>    gce_persistent_disk_csi_driver = optional(bool, false)<br>    gcp_filestore_csi_driver       = optional(bool, false)<br>    gcs_fuse_csi_driver            = optional(bool, false)<br>    horizontal_pod_autoscaling     = optional(bool, false)<br>    http_load_balancing            = optional(bool, false)<br>    istio = optional(object({<br>      enable_tls = bool<br>    }))<br>    kalm           = optional(bool, false)<br>    network_policy = optional(bool, false)<br>    stateful_ha    = optional(bool, false)<br>  })</pre> | <pre>{<br>  "horizontal_pod_autoscaling": true,<br>  "http_load_balancing": true<br>}</pre> | no |
| enable\_features | Enable cluster-level features. Certain features allow configuration. | <pre>object({<br>    binary_authorization = optional(bool, false)<br>    cilium_clusterwide_network_policy = optional(bool, false)<br>    cost_management      = optional(bool, false)<br>    dns = optional(object({<br>      provider = optional(string)<br>      scope    = optional(string)<br>      domain   = optional(string)<br>    }))<br>    database_encryption = optional(object({<br>      state    = string<br>      key_name = string<br>    }))<br>    dataplane_v2         = optional(bool, false)<br>    fqdn_network_policy  = optional(bool, false)<br>    gateway_api          = optional(bool, false)<br>    groups_for_rbac      = optional(string)<br>    image_streaming      = optional(bool, false)<br>    intranode_visibility = optional(bool, false)<br>    l4_ilb_subsetting    = optional(bool, false)<br>    mesh_certificates    = optional(bool)<br>    pod_security_policy  = optional(bool, false)<br>    resource_usage_export = optional(object({<br>      dataset                              = string<br>      enable_network_egress_metering       = optional(bool)<br>      enable_resource_consumption_metering = optional(bool)<br>    }))<br>    service_external_ips = optional(bool, true)<br>    shielded_nodes = optional(bool, false)<br>    tpu            = optional(bool, false)<br>    upgrade_notifications = optional(object({<br>      topic_id = optional(string)<br>    }))<br>    vertical_pod_autoscaling = optional(bool, false)<br>    workload_identity        = optional(bool, true)<br>    identity_service_config  = optional(bool, false)<br>  })</pre> | <pre>{<br>  "workload_identity": true<br>}</pre> | no |
| issue\_client\_certificate | Enable issuing client certificate. | `bool` | `false` | no |
| labels | Cluster resource labels. | `map(string)` | `null` | no |
| location | Cluster zone or region. | `string` | n/a | yes |
| logging\_config | Logging configuration. | <pre>object({<br>    enable_system_logs             = optional(bool, true)<br>    enable_workloads_logs          = optional(bool, false)<br>    enable_api_server_logs         = optional(bool, false)<br>    enable_scheduler_logs          = optional(bool, false)<br>    enable_controller_manager_logs = optional(bool, false)<br>  })</pre> | `{}` | no |
| maintenance\_config | Maintenance window configuration. | <pre>object({<br>    daily_window_start_time = optional(string)<br>    recurring_window = optional(object({<br>      start_time = string<br>      end_time   = string<br>      recurrence = string<br>    }))<br>    maintenance_exclusions = optional(list(object({<br>      name       = string<br>      start_time = string<br>      end_time   = string<br>      scope      = optional(string)<br>    })))<br>  })</pre> | <pre>{<br>  "daily_window_start_time": "03:00",<br>  "maintenance_exclusion": [],<br>  "recurring_window": null<br>}</pre> | no |
| max\_pods\_per\_node | Maximum number of pods per node in this cluster. | `number` | `110` | no |
| min\_master\_version | Minimum version of the master, defaults to the version of the most recent official release. | `string` | `null` | no |
| monitoring\_config | Monitoring configuration. Google Cloud Managed Service for Prometheus is enabled by default. | <pre>object({<br>    enable_system_metrics = optional(bool, true)<br><br>    # Control plane metrics<br>    enable_api_server_metrics         = optional(bool, false)<br>    enable_controller_manager_metrics = optional(bool, false)<br>    enable_scheduler_metrics          = optional(bool, false)<br><br>    # Kube state metrics<br>    enable_daemonset_metrics   = optional(bool, false)<br>    enable_deployment_metrics  = optional(bool, false)<br>    enable_hpa_metrics         = optional(bool, false)<br>    enable_pod_metrics         = optional(bool, false)<br>    enable_statefulset_metrics = optional(bool, false)<br>    enable_storage_metrics     = optional(bool, false)<br><br>    # Google Cloud Managed Service for Prometheus<br>    enable_managed_prometheus = optional(bool, true)<br>    advanced_datapath_observability = optional(object({<br>      enable_metrics = bool<br>      enable_relay   = optional(bool)<br>    }))<br>  })</pre> | `{}` | no |
| name | Cluster name. | `string` | n/a | yes |
| node\_config | Node-level configuration. | <pre>object({<br>    boot_disk_kms_key = optional(string)<br>    service_account   = optional(string)<br>    tags              = optional(list(string))<br>    k8s_labels        = optional(map(string))<br>    labels            = optional(map(string))<br>  })</pre> | `{}` | no |
| node\_locations | Zones in which the cluster's nodes are located. | `list(string)` | `[]` | no |
| private\_cluster\_config | Private cluster configuration. | <pre>object({<br>    enable_private_endpoint = optional(bool)<br>    master_global_access    = optional(bool)<br>    peering_config = optional(object({<br>      export_routes = optional(bool)<br>      import_routes = optional(bool)<br>      project_id    = optional(string)<br>    }))<br>  })</pre> | `null` | no |
| project\_id | Cluster project id. | `string` | n/a | yes |
| release\_channel | Release channel for GKE upgrades. | `string` | `null` | no |
| vpc\_config | VPC-level configuration. | <pre>object({<br>    network                = string<br>    subnetwork             = string<br>    master_ipv4_cidr_block = optional(string)<br>    master_endpoint_subnetwork = optional(string)<br>    secondary_range_blocks = optional(object({<br>      pods     = string<br>      services = string<br>    }))<br>    secondary_range_names = optional(object({<br>      pods     = optional(string, "pods")<br>      services = optional(string, "services")<br>    }))<br>    additional_ranges        = optional(list(string))<br>    master_authorized_ranges = optional(map(string))<br>    stack_type               = optional(string)<br>  })</pre> | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| ca\_certificate | Public certificate of the cluster (base64-encoded). |
| cluster | Cluster resource. |
| endpoint | Cluster endpoint. |
| id | Fully qualified cluster id. |
| location | Cluster location. |
| master\_version | Master version. |
| name | Cluster name. |
| notifications | GKE PubSub notifications topic. |
| peering\_name | Name of the GKE cluster's VPC Network Peering. |
| self\_link | Cluster self link. |
| workload\_identity\_pool | Workload identity pool. |

<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
