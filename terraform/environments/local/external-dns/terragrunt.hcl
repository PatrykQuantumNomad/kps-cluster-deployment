# --------------------------------------------------------------------------------------------------
# Include configurations that are common used across multiple environments.
# --------------------------------------------------------------------------------------------------

# Include the root `terragrunt.hcl` configuration. The root configuration contains settings that are
# common across all components and environments, such as how to configure remote state.
include "root" {
  path = find_in_parent_folders()
}

# --------------------------------------------------------------------------------------------------
# Include the module
# --------------------------------------------------------------------------------------------------
terraform {
    source = "../../../modules/external-dns"
}

# --------------------------------------------------------------------------------------------------
# Override parameters for this environment
# --------------------------------------------------------------------------------------------------
inputs = {
  kubernetes_deployment_configuration = {
      config_path   = "~/.kube/config"
      namespace     = "kps"
    }
}
