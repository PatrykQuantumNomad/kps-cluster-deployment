# GKE nodepool module

This module allows simplified creation and management of individual GKE nodepools, setting sensible defaults (eg a service account is created for nodes if none is set) and allowing for less verbose usage in most use cases.

## Example usage

### Module defaults

If no specific node configuration is set via variables, the module uses the provider's defaults only setting OAuth scopes to a minimal working set and the node machine type to `n1-standard-1`. The service account set by the provider in this case is the GCE default service account.

```hcl
module "cluster-1-nodepool-1" {
  source       = "../modules/gke_nodepool"
  project_id   = "myproject"
  cluster_name = "cluster-1"
  location     = "europe-west1-b"
  name         = "nodepool-1"
}
```

### Internally managed service account

There are three different approaches to defining the nodes service account, all depending on the `service_account` variable where the `create` attribute controls creation of a new service account by this module, and the `email` attribute controls the actual service account to use.

If you create a new service account, its resource and email (in both plain and IAM formats) are then available in outputs to reference it in other modules or resources.

#### GCE default service account

To use the GCE default service account, you can ignore the variable which is equivalent to `{ create = null, email = null }`. This is what the first example of this document does.

#### Externally defined service account

To use an existing service account, pass in just the `email` attribute. If you do this, will most likely want to use the `cloud-platform` scope.

```hcl
module "cluster-1-nodepool-1" {
  source       = "../modules/gke_nodepool"
  project_id   = "myproject"
  cluster_name = "cluster-1"
  location     = "europe-west1-b"
  name         = "nodepool-1"
  service_account = {
    email        = "foo-bar@myproject.iam.gserviceaccount.com"
    oauth_scopes = ["https://www.googleapis.com/auth/cloud-platform"]
  }
}
```

#### Auto-created service account

To have the module create a service account, set the `create` attribute to `true` and optionally pass the desired account id in `email`.

```hcl
module "cluster-1-nodepool-1" {
  source       = "../modules/gke_nodepool"
  project_id   = "myproject"
  cluster_name = "cluster-1"
  location     = "europe-west1-b"
  name         = "nodepool-1"
  service_account = {
    create       = true
    email        = "spam-eggs" # optional
    oauth_scopes = ["https://www.googleapis.com/auth/cloud-platform"]
  }
}
```
### Node & node pool configuration

```hcl
module "cluster-1-nodepool-1" {
  source       = "../modules/gke_nodepool"
  project_id   = "myproject"
  cluster_name = "cluster-1"
  location     = "europe-west1-b"
  name         = "nodepool-1"
  labels       = { environment = "dev" }
  service_account = {
    create       = true
    email        = "nodepool-1" # optional
    oauth_scopes = ["https://www.googleapis.com/auth/cloud-platform"]
  }
  node_config = {
    machine_type        = "n2-standard-2"
    disk_size_gb        = 50
    disk_type           = "pd-ssd"
    ephemeral_ssd_count = 1
    gvnic               = true
    spot                = true
  }
  nodepool_config = {
    autoscaling = {
      max_node_count = 10
      min_node_count = 1
    }
    management = {
      auto_repair  = true
      auto_upgrade = false
    }
  }
}
```

### GPU Node & node pool configuration

```hcl
module "cluster-1-nodepool-gpu-1" {
  source       = "../modules/gke_nodepool"
  project_id   = "myproject"
  cluster_name = "cluster-1"
  location     = "europe-west4-a"
  name         = "nodepool-gpu-1"
  labels       = { environment = "dev" }
  service_account = {
    create       = true
    email        = "nodepool-gpu-1" # optional
    oauth_scopes = ["https://www.googleapis.com/auth/cloud-platform"]
  }
  node_config = {
    machine_type        = "a2-highgpu-1g"
    disk_size_gb        = 50
    disk_type           = "pd-ssd"
    ephemeral_ssd_count = 1
    gvnic               = true
    spot                = true
    guest_accelerator = {
      type  = "nvidia-tesla-a100"
      count = 1
      gpu_driver = {
        version = "LATEST"
      }
    }
  }
}
```

<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| cluster\_id | Cluster id. Optional, but providing cluster\_id is recommended to prevent cluster misconfiguration in some of the edge cases. | `string` | `null` | no |
| cluster\_name | Cluster name. | `string` | n/a | yes |
| gke\_version | Kubernetes nodes version. Ignored if auto\_upgrade is set in management\_config. | `string` | `null` | no |
| labels | Kubernetes labels applied to each node. | `map(string)` | `{}` | no |
| location | Cluster location. | `string` | n/a | yes |
| max\_pods\_per\_node | Maximum number of pods per node. | `number` | `null` | no |
| name | Optional nodepool name. | `string` | `null` | no |
| node\_config | Node-level configuration. | <pre>object({<br>    boot_disk_kms_key   = optional(string)<br>    disk_size_gb        = optional(number)<br>    disk_type           = optional(string)<br>    ephemeral_ssd_count = optional(number)<br>    gcfs                = optional(bool, false)<br>    guest_accelerator = optional(object({<br>      count = number<br>      type  = string<br>      gpu_driver = optional(object({<br>        version                    = string<br>        partition_size             = optional(string)<br>        max_shared_clients_per_gpu = optional(number)<br>      }))<br>    }))<br>    local_nvme_ssd_count = optional(number)<br>    gvnic                = optional(bool, false)<br>    image_type           = optional(string)<br>    kubelet_config = optional(object({<br>      cpu_manager_policy   = string<br>      cpu_cfs_quota        = optional(bool)<br>      cpu_cfs_quota_period = optional(string)<br>      pod_pids_limit       = optional(number)<br>    }))<br>    linux_node_config = optional(object({<br>      sysctls     = optional(map(string))<br>      cgroup_mode = optional(string)<br>    }))<br>    local_ssd_count       = optional(number)<br>    machine_type          = optional(string)<br>    metadata              = optional(map(string))<br>    min_cpu_platform      = optional(string)<br>    preemptible           = optional(bool)<br>    sandbox_config_gvisor = optional(bool)<br>    shielded_instance_config = optional(object({<br>      enable_integrity_monitoring = optional(bool)<br>      enable_secure_boot          = optional(bool)<br>    }))<br>    spot                          = optional(bool)<br>    workload_metadata_config_mode = optional(string)<br>  })</pre> | <pre>{<br>  "disk_type": "pd-balanced"<br>}</pre> | no |
| node\_count | Number of nodes per instance group. Initial value can only be changed by recreation, current is ignored when autoscaling is used. | <pre>object({<br>    current = optional(number)<br>    initial = number<br>  })</pre> | <pre>{<br>  "initial": 1<br>}</pre> | no |
| node\_locations | Node locations. | `list(string)` | `null` | no |
| nodepool\_config | Nodepool-level configuration. | <pre>object({<br>    autoscaling = optional(object({<br>      location_policy = optional(string)<br>      max_node_count  = optional(number)<br>      min_node_count  = optional(number)<br>      use_total_nodes = optional(bool, false)<br>    }))<br>    management = optional(object({<br>      auto_repair  = optional(bool)<br>      auto_upgrade = optional(bool)<br>    }))<br>    # placement_policy = optional(bool)<br>    upgrade_settings = optional(object({<br>      max_surge       = number<br>      max_unavailable = number<br>    }))<br>  })</pre> | `null` | no |
| pod\_range | Pod secondary range configuration. | <pre>object({<br>    secondary_pod_range = object({<br>      name                 = string<br>      cidr                 = optional(string)<br>      create               = optional(bool)<br>      enable_private_nodes = optional(bool)<br>    })<br>  })</pre> | `null` | no |
| project\_id | Cluster project id. | `string` | n/a | yes |
| reservation\_affinity | Configuration of the desired reservation which instances could take capacity from. | <pre>object({<br>    consume_reservation_type = string<br>    key                      = optional(string)<br>    values                   = optional(list(string))<br>  })</pre> | `null` | no |
| service\_account | Nodepool service account. If this variable is set to null, the default GCE service account will be used. If set and email is null, a service account will be created. If scopes are null a default will be used. | <pre>object({<br>    create       = optional(bool, false)<br>    email        = optional(string)<br>    oauth_scopes = optional(list(string))<br>  })</pre> | `{}` | no |
| sole\_tenant\_nodegroup | Sole tenant node group. | `string` | `null` | no |
| tags | Network tags applied to nodes. | `list(string)` | `null` | no |
| taints | Kubernetes taints applied to all nodes. | <pre>map(object({<br>    value  = string<br>    effect = string<br>  }))</pre> | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | Fully qualified nodepool id. |
| labels | Kubernetes node labels can be used in node selectors to control how workloads are scheduled to your nodes. |
| name | Nodepool name. |
| service\_account\_email | Service account email. |
| service\_account\_iam\_email | Service account email. |

<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
