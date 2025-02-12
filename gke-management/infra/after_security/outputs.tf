/**
 * Outputs for GKE cluster management.
 *
 * Copyright 2023 Translucent Computing Inc.
 */

# Namespaces

output "kubert_sso_namespace" {
  description = "Kubert Namespace where SSO tools are deployed."
  value = kubernetes_namespace.kubert_sso.metadata[0].name
}

output "kubert_observability_namespace" {
  description = "Kubert Namespace where observability tools are deployed."
  value = kubernetes_namespace.kubert_observability.metadata[0].name
}

output "observability_monitoring_namespace_matchlabel_key" {
  value       = var.observability_namespace_selector_key
  description = "Namespace matchlabel key for observability."
}

output "observability_monitoring_namespace_matchlabel_value" {
  value       = var.observability_namespace_selector_value
  description = "Namespace matchlabel value for observability."
}

output "kubert_assistant_namespace" {
  description = "Kubert Namespace where assistant tools are deployed."
  value = kubernetes_namespace.kubert_assistant.metadata[0].name
}

output "kubert_langflow_namespace" {
  description = "Kubert Namespace where LangFlow is deployed."
  value = kubernetes_namespace.kubert_langflow.metadata[0].name
}
