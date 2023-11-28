#==========================================================================
#
#   Usage: Block created to auto-generate the provider.tf based on the
#   parameters provided.
#
#   Doc: https://terragrunt.gruntwork.io/docs/reference/config-blocks-and-attributes/#generate
#
#   Parameters:
#   if_exists: if skip, will not overwrite existing files
#
#==========================================================================
generate "provider" {
  path = "provider.tf"

  if_exists = "skip"

  contents = <<EOF
provider "helm" {
  # Several Kubernetes authentication methods are possible: https://registry.terraform.io/providers/hashicorp/kubernetes/latest/docs#authentication
  kubernetes {
    config_path = pathexpand(var.kubernetes_deployment_configuration.config_path)
  }
}

provider "kubernetes" {
  config_path = pathexpand(var.kubernetes_deployment_configuration.config_path)
}

terraform {
  required_version = "~> 1.5.2"

  required_providers {
    helm = {
      version = "2.12.0"
    }
    kubernetes = {
      version = "2.24.0"
    }
  }
}
EOF
}
