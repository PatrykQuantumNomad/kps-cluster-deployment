/*
    Copyright 2022 Translucent Computing Inc

    Creating storage classes to be used with dynamic provisioning.
*/

# Create storage class with retain policy and immediate binding mode
resource "kubernetes_storage_class" "storage-csi-standard-retain-immediate" {
  metadata {
    name = var.gke_storageclass_standard_retain_immediate
  }
  storage_provisioner = "pd.csi.storage.gke.io"
  reclaim_policy      = "Retain"
  parameters = {
    type = "pd-standard"
  }
  volume_binding_mode    = "Immediate"
  allow_volume_expansion = true
}

# Create storage class with retain policy and wait for first consumer binding mode
resource "kubernetes_storage_class" "storage-csi-standard-retain-wait" {
  metadata {
    name = var.gke_storageclass_standard_retain_wait
  }
  storage_provisioner = "pd.csi.storage.gke.io"
  reclaim_policy      = "Retain"
  parameters = {
    type = "pd-standard"
  }
  volume_binding_mode    = "WaitForFirstConsumer"
  allow_volume_expansion = true
}

# Create storage class with delete policy and immediate binding mode
resource "kubernetes_storage_class" "storage-csi-standard-delete-immediate" {
  metadata {
    name = var.gke_storageclass_standard_delete_immediate
  }
  storage_provisioner = "pd.csi.storage.gke.io"
  reclaim_policy      = "Delete"
  parameters = {
    type = "pd-standard"
  }
  volume_binding_mode    = "Immediate"
  allow_volume_expansion = true
}

# Create storage class with delete policy and wait for first consumer binding mode
resource "kubernetes_storage_class" "storage-csi-standard-delete-wait" {
  metadata {
    name = var.gke_storageclass_standard_delete_wait
  }
  storage_provisioner = "pd.csi.storage.gke.io"
  reclaim_policy      = "Delete"
  parameters = {
    type = "pd-standard"
  }
  volume_binding_mode    = "WaitForFirstConsumer"
  allow_volume_expansion = true
}
