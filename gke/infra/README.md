# IMPORTANT

When applying cluster change there might be additional changes to apply
because of GCP automatic updates, like GKE version updates.
We do not want to roll back such updates.
Only apply specific target to update GKE and avoid additional changes.

```bash
terragrunt apply -target=module.cluster.google_container_cluster.cluster
```

<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| backup\_plans | Cluster backup plans. | <pre>map(object({<br>      region                            = string<br>      applications                      = optional(map(list(string)))<br>      encryption_key                    = optional(string)<br>      include_secrets                   = optional(bool, true)<br>      include_volume_data               = optional(bool, true)<br>      namespaces                        = optional(list(string))<br>      schedule                          = optional(string)<br>      retention_policy_days             = optional(number)<br>      retention_policy_lock             = optional(bool, false)<br>      retention_policy_delete_lock_days = optional(number)<br>      description                       = string<br>  }))</pre> | `{}` | no |
| cluster\_name | Cluster name. | `string` | n/a | yes |
| cluster\_network\_config | Cluster network configuration. | <pre>object({<br>    pods_cidr_name                = string<br>    services_cidr_name            = string<br>    master_authorized_cidr_blocks = map(string)<br>    master_ipv4_cidr_block        = string<br>  })</pre> | n/a | yes |
| data\_atlantis\_bucket | The GCS bucket where the Atlantis configuration is stored. | `string` | n/a | yes |
| data\_atlantis\_bucket\_prefix | The GCS bucket prefix where the Atlantis configuration is stored. | `string` | n/a | yes |
| data\_bastion\_bucket | The GCS bucket where the Bastion host configuration is stored. | `string` | n/a | yes |
| data\_bastion\_bucket\_prefix | The GCS bucket prefix where the Bastion host configuration is stored. | `string` | n/a | yes |
| data\_kms\_bucket | The GCS bucket where the KMS configuration is stored. | `string` | n/a | yes |
| data\_kms\_bucket\_prefix | The GCS bucket prefix where the KMS configuration is stored. | `string` | n/a | yes |
| data\_vpc\_bucket | The GCS bucket where the VPC configuration is stored. | `string` | n/a | yes |
| data\_vpc\_bucket\_prefix | The GCS bucket prefix where the VPC configuration is stored. | `string` | n/a | yes |
| deletion\_protection | Whether or not to allow Terraform to destroy the cluster. Unless this field is set to false in Terraform state, a terraform destroy or terraform apply that would delete the cluster will fail. | `bool` | `true` | no |
| enable\_backup\_agent | Enable backup ups fro the cluster. | `any` | n/a | yes |
| environment | The deployment environment. | `string` | n/a | yes |
| gke\_usage\_metering\_dataset | GKE usage metering tracks information about the resource requests and actual resource usage of your cluster's workloads. | `string` | n/a | yes |
| location | Cluster zone or region. | `string` | n/a | yes |
| maintenance\_config | Maintenance window configuration | <pre>object({<br>      start_time = string<br>      end_time   = string<br>      recurrence = string<br>    })</pre> | n/a | yes |
| max\_pods\_per\_node | Maximum number of pods per node in this cluster. | `number` | n/a | yes |
| node\_locations | Zones in which the cluster's nodes are located. | `list(string)` | `[]` | no |
| node\_pools | GKE node pools configuration. | <pre>map(object({<br>    gke_version        = string<br>    machine_type       = string<br>    image_type         = string<br>    disk_size_gb       = number<br>    disk_type          = string<br>    preemptible        = optional(bool)<br>    spot               = optional(bool)<br>    initial_node_count = number<br>    min_node_count     = number<br>    max_node_count     = number<br>    node_selector      = optional(map(string))<br>    node_locations     = list(string)<br>    location_policy    = optional(string)<br>    guest_accelerator = optional(object({<br>      type = string<br>      count = number<br>      gpu_driver = object({<br>        version = string<br>      })<br>      gpu_sharing_config = object({<br>        gpu_sharing_strategy = string<br>        max_shared_clients_per_gpu = number<br>      })<br>    }))<br>  }))</pre> | n/a | yes |
| project\_id | Project ID. | `string` | n/a | yes |
| region | The primary region for a subnet. | `string` | n/a | yes |
| short\_region | The short name version of the primary region. | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| get\_credentials | GKE get-credentials command |
| id | Fully qualified cluster id. |
| location | Cluster location. |
| name | Cluster name. |
| node\_pools | Node pools created in the cluster |
| self\_link | Cluster self link. |
| workload\_identity\_pool | Workload identity pool. |

<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
