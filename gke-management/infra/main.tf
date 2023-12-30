/**
 * Main resources for GKE cluster management.
 *
 * Copyright 2023 Translucent Computing Inc.
 */

resource "kubernetes_namespace" "kubert_ingress" {
  metadata {
    name = var.kubert_ingress_namespace
  }

  lifecycle {
      prevent_destroy = true
  }
}
