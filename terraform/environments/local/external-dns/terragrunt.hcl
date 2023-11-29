# --------------------------------------------------------------------------------------------------
# Include the module
# --------------------------------------------------------------------------------------------------
terraform {
    source = "../../../modules/external-dns"
}

# --------------------------------------------------------------------------------------------------
# Include all root `terragrunt.hcl` configurations.
# Root configurations contain settings that are common across all components and/or
# environments.
# --------------------------------------------------------------------------------------------------
include "root" {
  path = find_in_parent_folders()
}

# --------------------------------------------------------------------------------------------------
# Block to generate the helm_values.yaml for the terraform module for this environmnet
# --------------------------------------------------------------------------------------------------
generate "helm_values" {
  path = "helm_values.yaml"
  if_exists = "overwrite"
  contents = <<EOF
resources:
  limits:
     cpu: 20m
     memory: 50Mi
  requests:
     cpu: 20m
     memory: 50Mi
EOF
}

# --------------------------------------------------------------------------------------------------
# Set variables for this environment
# --------------------------------------------------------------------------------------------------
inputs = {
  kubernetes_deployment_configuration = {
      config_path   = "~/.kube/config"
      namespace     = "kps"
    }
}
