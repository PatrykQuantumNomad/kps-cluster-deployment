# --------------------------------------------------------------------------------------------------
# Block to generate provider.tf for the terraform module if it doesn't exist
# --------------------------------------------------------------------------------------------------
generate "provider" {
  path = "provider.tf"
  if_exists = "skip"
  contents = <<EOF
provider "helm" {
  kubernetes {
    config_path = pathexpand(var.kubernetes_deployment_configuration.config_path)
  }
}

terraform {
  required_version = "~> 1.5.2"

  required_providers {
    helm = {
      version = "2.12.0"
    }
  }
}
EOF
}
