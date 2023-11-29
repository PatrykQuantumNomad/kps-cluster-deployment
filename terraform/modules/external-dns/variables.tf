variable "kubernetes_deployment_configuration" {
  description = "Configuration for deployment to a kubernetes cluster."
  type = object({
    config_path   = string
    namespace     = string
  })
}
