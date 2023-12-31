resource "kubernetes_manifest" "clusterissuer_testing_test" {
  manifest = {
    "apiVersion" = "cert-manager.io/v1"
    "kind" = "ClusterIssuer"
    "metadata" = {
      "name" = "test"
      "namespace" = "testing"
    }
    "spec" = {
      "selfSigned" = {}
    }
  }
}
