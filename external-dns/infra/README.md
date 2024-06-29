<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| chart\_release\_name | Helm chart release name | `string` | n/a | yes |
| chart\_version | Helm chart version to deploy. | `string` | n/a | yes |
| cluster\_location | Cluster zone or region. | `string` | n/a | yes |
| cluster\_name | Cluster name. | `string` | n/a | yes |
| data\_gke\_man\_bucket | TF state GCS bucket for GKE management | `string` | n/a | yes |
| data\_gke\_man\_bucket\_prefix | Folder for the GCS bucket for GKE management | `string` | n/a | yes |
| data\_ingress\_bucket | The GCS bucket where the Ingress configuration is stored. | `string` | n/a | yes |
| data\_ingress\_bucket\_prefix | The GCS bucket prefix where the Ingress configuration is stored. | `string` | n/a | yes |
| data\_prom\_stack\_bucket | TF state GCS bucket for Prom Stack deployment. | `string` | n/a | yes |
| data\_prom\_stack\_bucket\_prefix | Folder for the GCS bucket for Prom Stack deployment. | `string` | n/a | yes |
| enable\_metrics | Flag to metrics resource creation | `bool` | `false` | no |
| environment | The deployment environment. | `string` | n/a | yes |
| external\_service\_account\_name | Service account name to be used with external DNS. | `string` | n/a | yes |
| impersonate\_account | The service account that TF used for Google provider. | `string` | n/a | yes |
| project\_id | Project ID. | `string` | n/a | yes |
| resources | Compute Resources required by the container. CPU/RAM requests/limits | <pre>object({<br>    requests = object({<br>      cpu    = string<br>      memory = string<br>    })<br>    limits = object({<br>      cpu    = string<br>      memory = string<br>    })<br>  })</pre> | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| dns\_secret\_key\_name | Name of Kubernetes secret key name where Google SA is stored that allows access to Cloud DNS |
| dns\_secret\_name | Name of Kubernetes secret where Google SA is stored that allows access to Cloud DNS |

<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->