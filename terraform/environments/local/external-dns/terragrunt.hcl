# --------------------------------------------------------------------------------------------------
# Include the module
# --------------------------------------------------------------------------------------------------
terraform {
    source = "../../../modules/external-dns"
}

# --------------------------------------------------------------------------------------------------
# Include the root `terragrunt.hcl` configuration
# --------------------------------------------------------------------------------------------------
include "root" {
  path = find_in_parent_folders()
}

# --------------------------------------------------------------------------------------------------
# Generate helm_values.yaml if it doesn't exist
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
      config_path     = "~/.kube/config"
      config_context  = "kind-local"
      namespace       = "kps"
    }
}
