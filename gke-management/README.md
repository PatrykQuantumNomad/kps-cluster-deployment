# GKE Management

This Terragrunt project manages the GKE resources that are common and used by other projects.

## Kubernetes StorageClasses for GKE

This Terraform code provisions a set of Kubernetes StorageClasses tailored for GKE.
These StorageClasses are designed for dynamic provisioning and are configurable to accommodate
various storage requirements.

The module creates four distinct StorageClasses, each with different combinations of reclaim
policies (Retain or Delete) and volume binding modes (Immediate or WaitForFirstConsumer),
using the Google Compute Engine persistent disk CSI driver. This setup allows for flexibility and
efficiency in managing storage resources in a Kubernetes environment.

The `Retain` reclaim policy keeps the underlying persistent disk when a PVC is deleted, whereas
the `Delete` policy removes it.

The `Immediate` binding mode provisions storage immediately upon PVC creation,
while `WaitForFirstConsumer` delays provisioning until a pod using the PVC is scheduled.

## GKE Cluster Namespace Management

This Terraform code is designed to manage crucial Kubernetes namespaces in the GKE environment. The namespaces created are integral to various operational aspects of the cluster, including ingress, security, Single Sign-On (SSO), and observability.

## Namespace Definitions

1. Ingress Namespace (kubert_ingress):
   - Purpose: Dedicated to managing ingress resources and controllers.
   - Name: kubert-ingress
2. Security Namespace (kubert_security):
   - Purpose: Used for deploying and managing security-related resources and applications.
   - Name: kubert-security
3. Single Sign-On Namespace (kubert_sso):
   - Purpose: Hosts resources related to Single Sign-On functionalities.
   - Name: kubert-sso
   - Labels: Configured with labels for Vault certificates and injector integration, along with Linkerd injection enabled.
   - Dependencies: Assumes deployment of Vault and Linkerd prior to creation.
4. Observability Namespace (kubert_observability):
   - Purpose: Dedicated to monitoring and observability tools and services.
   - Name: kubert-observability
   - Labels: Includes labels for Vault and Linkerd, similar to the SSO namespace.
