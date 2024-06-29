/**
 * Outputs for GKE cluster management.
 *
 * Copyright 2023 Translucent Computing Inc.
 */

# Storage classes

output "storageclass_standard_retain_immediate" {
  value       = var.gke_storageclass_standard_retain_immediate
  description = "Storage class with pd-standard and retain police with immediate volume binding"
}
output "storageclass_standard_retain_wait" {
  value       = var.gke_storageclass_standard_retain_wait
  description = "Storage class with pd-standard and retain police with wait for first consumer volume binding"
}
output "storageclass_standard_delete_immediate" {
  value       = var.gke_storageclass_standard_delete_immediate
  description = "Storage class with pd-standard and delete police with immediate volume binding"
}
output "storageclass_standard_delete_wait" {
  value       = var.gke_storageclass_standard_delete_wait
  description = "Storage class with pd-standard and delete police with wait for first consumer volume binding"
}

# Namespaces

output "kubert_ingress_namespace" {
  description = "Kubert Namespace where ingress tools are deployed."
  value = kubernetes_namespace.kubert_ingress.metadata[0].name
}

output "kubert_security_namespace" {
  description = "Kubert Namespace where security tools are deployed."
  value = kubernetes_namespace.kubert_security.metadata[0].name
}

# output "kubert_sso_namespace" {
#   description = "Kubert Namespace where SSO tools are deployed."
#   value = kubernetes_namespace.kubert_sso.metadata[0].name
# }

# output "kubert_observability_namespace" {
#   description = "Kubert Namespace where observability tools are deployed."
#   value = kubernetes_namespace.kubert_observability.metadata[0].name
# }

# output "observability_monitoring_namespace_matchlabel_key" {
#   value       = var.observability_namespace_selector_key
#   description = "Namespace matchlabel key for observability."
# }

# output "observability_monitoring_namespace_matchlabel_value" {
#   value       = var.observability_namespace_selector_value
#   description = "Namespace matchlabel value for observability."
# }

# output "kubert_assistant_namespace" {
#   description = "Kubert Namespace where assistant tools are deployed."
#   value = kubernetes_namespace.kubert_assistant.metadata[0].name
# }
