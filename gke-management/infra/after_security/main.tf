/**
 * Main resources for GKE cluster management.
 *
 * Copyright 2023 Translucent Computing Inc.
 */

# Creating following namespace after Vault and Linkerd have been deployed

resource "kubernetes_namespace" "kubert_sso" {
  metadata {
    name = var.kubert_sso_namespace

    labels = {
      "${data.terraform_remote_state.vault.outputs.vault_cert_namespace_label_selector_key}" = "${data.terraform_remote_state.vault.outputs.vault_cert_namespace_label_selector_value}"
      "${data.terraform_remote_state.vault.outputs.vault_injector_namespace_label_selector_key}" = "${data.terraform_remote_state.vault.outputs.vault_injector_namespace_label_selector_value}"
      "${var.observability_namespace_selector_key}" = "${var.observability_namespace_selector_value}"
    }

    annotations = {
      "linkerd.io/inject" = "enabled"
    }
  }

  lifecycle {
      prevent_destroy = true
  }
}

resource "kubernetes_namespace" "kubert_observability" {
  metadata {
    name = var.kubert_observability_namespace

    labels = {
      "${data.terraform_remote_state.vault.outputs.vault_cert_namespace_label_selector_key}" = "${data.terraform_remote_state.vault.outputs.vault_cert_namespace_label_selector_value}"
      "${data.terraform_remote_state.vault.outputs.vault_injector_namespace_label_selector_key}" = "${data.terraform_remote_state.vault.outputs.vault_injector_namespace_label_selector_value}"
      "${var.observability_namespace_selector_key}" = "${var.observability_namespace_selector_value}"
    }

    annotations = {}
  }

  lifecycle {
      prevent_destroy = true
  }
}

resource "kubernetes_namespace" "kubert_assistant" {
  metadata {
    name = var.kubert_assistant_namespace

    labels = {
      "${data.terraform_remote_state.vault.outputs.vault_cert_namespace_label_selector_key}" = "${data.terraform_remote_state.vault.outputs.vault_cert_namespace_label_selector_value}"
      "${data.terraform_remote_state.vault.outputs.vault_injector_namespace_label_selector_key}" = "${data.terraform_remote_state.vault.outputs.vault_injector_namespace_label_selector_value}"
      "${var.observability_namespace_selector_key}" = "${var.observability_namespace_selector_value}"
    }

    annotations = {
      "linkerd.io/inject" = "enabled"
    }
  }

  lifecycle {
      prevent_destroy = true
  }
}

resource "kubernetes_namespace" "kubert_langflow" {
  metadata {
    name = var.kubert_langflow_namespace

    labels = {
      "${data.terraform_remote_state.vault.outputs.vault_cert_namespace_label_selector_key}" = "${data.terraform_remote_state.vault.outputs.vault_cert_namespace_label_selector_value}"
      "${data.terraform_remote_state.vault.outputs.vault_injector_namespace_label_selector_key}" = "${data.terraform_remote_state.vault.outputs.vault_injector_namespace_label_selector_value}"
      "${var.observability_namespace_selector_key}" = "${var.observability_namespace_selector_value}"
    }

    annotations = {
      "linkerd.io/inject" = "enabled"
    }
  }

  lifecycle {
      prevent_destroy = true
  }
}

# Update kube-system labels
module "kubectl" {
  source                 = "../../../../../../../modules/kubectl_wrapper"
  cluster_name           = data.google_container_cluster.cluster.name
  cluster_ca_certificate = data.google_container_cluster.cluster.master_auth[0].cluster_ca_certificate
  kube_host              = "https://${data.google_container_cluster.cluster.private_cluster_config[0].private_endpoint}"
  always-apply           = true
  command                = "kubectl label namespace kube-system ${var.observability_namespace_selector_key}=${var.observability_namespace_selector_value}"
}
