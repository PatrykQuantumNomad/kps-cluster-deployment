/**
 * Main resources for GKE cluster management.
 *
 * Copyright 2023 Translucent Computing Inc.
 */

resource "kubernetes_namespace" "kubert_ingress" {
  metadata {
    name = var.kubert_ingress_namespace

    labels = {
      "${var.observability_namespace_selector_key}" = "${var.observability_namespace_selector_value}"
    }
  }

  lifecycle {
      prevent_destroy = true
  }
}

resource "kubernetes_namespace" "kubert_security" {
  metadata {
    name = var.kubert_security_namespace

    labels = {
      "${var.observability_namespace_selector_key}" = "${var.observability_namespace_selector_value}"
    }
  }

  lifecycle {
      prevent_destroy = true
  }
}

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

    annotations = {
      "linkerd.io/inject" = "enabled"
    }
  }

  lifecycle {
      prevent_destroy = true
  }
}
