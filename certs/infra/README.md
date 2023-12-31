<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| acme\_email | Email used by Let's Encrypt | `string` | n/a | yes |
| cluster\_issuer\_letsencrypt\_prod\_name | Name of the Let's Encrypt clusterissuer used with prod URL | `string` | n/a | yes |
| cluster\_issuer\_letsencrypt\_prod\_url | Name of the Let's Encrypt prod URL | `string` | n/a | yes |
| cluster\_issuer\_letsencrypt\_stage\_name | Name of the Let's Encrypt clusterissuer used with stage URL | `string` | n/a | yes |
| cluster\_issuer\_letsencrypt\_stage\_url | Name of the Let's Encrypt stage URL | `string` | n/a | yes |
| cluster\_issuer\_selfsigned\_name | Name of the selfsigned clusterissuer | `string` | n/a | yes |
| cluster\_location | Cluster zone or region. | `string` | n/a | yes |
| cluster\_name | Cluster name. | `string` | n/a | yes |
| data\_external\_dns\_bucket | TF state GCS bucket for External DNS | `string` | n/a | yes |
| data\_external\_dns\_bucket\_prefix | Folder for the GCS bucket for External DNS | `string` | n/a | yes |
| data\_gke\_man\_bucket | TF state GCS bucket for GKE management | `string` | n/a | yes |
| data\_gke\_man\_bucket\_prefix | Folder for the GCS bucket for GKE management | `string` | n/a | yes |
| environment | The deployment environment. | `string` | n/a | yes |
| impersonate\_account | The service account that TF used for Google provider. | `string` | n/a | yes |
| project\_id | Project ID. | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| letsencrypt\_cluster\_issuer\_prod | Name of ClusterIssuer that use Let's Encrypt prod URL |
| letsencrypt\_cluster\_issuer\_stage | Name of ClusterIssuer that use Let's Encrypt stage URL |
| self\_signed\_cluster\_issuer | Name of Self-signed ClusterIssuer |

<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->