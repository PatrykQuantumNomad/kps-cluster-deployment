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
    annotations = {
      "linkerd.io/inject" = "enabled"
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
