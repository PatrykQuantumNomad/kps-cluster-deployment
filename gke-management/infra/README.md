<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| cluster\_location | Cluster zone or region. | `string` | n/a | yes |
| cluster\_name | Cluster name. | `string` | n/a | yes |
| data\_vault\_bucket | TF state GCS bucket for Vault deployment. | `string` | n/a | yes |
| data\_vault\_bucket\_prefix | Folder for the GCS bucket for Vault deployment. | `string` | n/a | yes |
| environment | The deployment environment. | `string` | n/a | yes |
| gke\_storageclass\_standard\_delete\_immediate | Stroage class for pd-standard that is deleted with immediate binding. | `string` | n/a | yes |
| gke\_storageclass\_standard\_delete\_wait | Stroage class for pd-standard that deleted with wait for first consumer binding. | `string` | n/a | yes |
| gke\_storageclass\_standard\_retain\_immediate | Stroage class for pd-standard that is retained and not deleted with immediate binding. | `string` | n/a | yes |
| gke\_storageclass\_standard\_retain\_wait | Stroage class for pd-standard that is retained and not deleted with wait for first consumer binding. | `string` | n/a | yes |
| impersonate\_account | The service account that TF used for Google provider. | `string` | n/a | yes |
| kubert\_assistant\_namespace | Kubert namespace that contains the assistant tools | `string` | n/a | yes |
| kubert\_ingress\_namespace | Kubert namespace that contains the ingress tools. | `string` | n/a | yes |
| kubert\_observability\_namespace | Kubert namespace that contains the observability tools | `string` | n/a | yes |
| kubert\_security\_namespace | Kubert namespace that contains the security tools | `string` | n/a | yes |
| kubert\_sso\_namespace | Kubert namespace that contains the SSO tools | `string` | n/a | yes |
| observability\_namespace\_selector\_key | Observability key for match labels used for namespace selector | `string` | n/a | yes |
| observability\_namespace\_selector\_value | Observability value for match labels used for namespace selector | `string` | n/a | yes |
| project\_id | Project ID. | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| kubert\_assistant\_namespace | Kubert Namespace where assistant tools are deployed. |
| kubert\_ingress\_namespace | Kubert Namespace where ingress tools are deployed. |
| kubert\_observability\_namespace | Kubert Namespace where observability tools are deployed. |
| kubert\_security\_namespace | Kubert Namespace where security tools are deployed. |
| kubert\_sso\_namespace | Kubert Namespace where SSO tools are deployed. |
| observability\_monitoring\_namespace\_matchlabel\_key | Namespace matchlabel key for observability. |
| observability\_monitoring\_namespace\_matchlabel\_value | Namespace matchlabel value for observability. |
| storageclass\_standard\_delete\_immediate | Storage class with pd-standard and delete police with immediate volume binding |
| storageclass\_standard\_delete\_wait | Storage class with pd-standard and delete police with wait for first consumer volume binding |
| storageclass\_standard\_retain\_immediate | Storage class with pd-standard and retain police with immediate volume binding |
| storageclass\_standard\_retain\_wait | Storage class with pd-standard and retain police with wait for first consumer volume binding |

<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->