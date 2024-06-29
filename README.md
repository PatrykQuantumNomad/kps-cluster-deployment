# Kubernetes Infrastructure Deployment

## Project Overview

This project automates the deployment of various components in a Kubernetes infrastructure using Terraform, Terragrunt, and Helm. The deployment sequence follows a specific order to ensure dependencies are correctly established, starting from the Google Kubernetes Engine (GKE) setup to deploying various Kubernetes components and services.

## Project Structure

The project is organized into several directories, each responsible for deploying specific components.

```sh
├── cert-manager
│   ├── environments
│   │   ├── prod
│   └── infra
├── certs
│   ├── environments
│   │   ├── prod
│   └── infra
├── external-dns
│   ├── environments
│   │   ├── prod
│   └── infra
├── gke
│   ├── environments
│   │   ├── prod
│   └── infra
├── gke-management
│   ├── environments
│   │   ├── prod
│   │   │   ├── after_security
│   │   │   └── initial
│   └── infra
│       ├── after_security
│       └── initial
├── nginx-ingress
│   ├── environments
│   │   ├── prod
│   └── infra
```

## Deployment Sequence

To ensure a smooth and error-free deployment, follow this sequence of steps:

1. **GKE Cluster Deployment**
   - Deploy the GKE cluster by navigating to the `gke` directory and running the Terragrunt configuration.
   - This will set up the base Kubernetes cluster where all subsequent components will be deployed.

2. **GKE Management - Initial Setup**
   - Deploy the initial GKE management configuration located in `gke-management/infra/initial`.
   - This includes necessary storage classes and basic configurations needed before deploying any other components.

3. **Cert-Manager Deployment (without metrics)**
   - Deploy the cert-manager component by navigating to the `cert-manager` directory and running the Terragrunt configuration.
   - Ensure the `enable_metrics` variable is set to `false` to deploy without metrics initially.

4. **Ingress-NGINX Controller Deployment (without metrics)**
   - Deploy the NGINX Ingress controller by navigating to the `nginx-ingress` directory and running the Terragrunt configuration.
   - Ensure the `enable_metrics` variable is set to `false` to deploy without metrics initially.

5. **External DNS Deployment (without metrics)**
   - Deploy the external DNS component by navigating to the `external-dns` directory and running the Terragrunt configuration.
   - Ensure the `enable_metrics` variable is set to `false` to deploy without metrics initially.

6. **Certificates Deployment**
   - Deploy the certificates management component by navigating to the `certs` directory and running the Terragrunt configuration.
   - This component handles the creation and management of TLS certificates within the cluster.

7. **GKE Management - After Security Setup**
   - Once the Kubernetes security configurations (handled by Kubert Security or similar) are in place, deploy the after security setup located in `gke-management/infra/after_security`.
   - This completes the GKE management configurations.

## Enabling Metrics

Once all the above components are deployed and the observability stack (Prometheus, Grafana) is in place, follow these steps to redeploy with metrics enabled:

1. **Redeploy Cert-Manager with Metrics**
   - Update the `enable_metrics` variable to `true` in the `cert-manager/environments/prod/terragrunt.hcl` file.
   - Run the Terragrunt configuration to redeploy cert-manager with metrics enabled.

2. **Redeploy Ingress-NGINX Controller with Metrics**
   - Update the `enable_metrics` variable to `true` in the `nginx-ingress/environments/prod/terragrunt.hcl` file.
   - Run the Terragrunt configuration to redeploy the NGINX Ingress controller with metrics enabled.

3. **Redeploy External DNS with Metrics**
   - Update the `enable_metrics` variable to `true` in the `external-dns/environments/prod/terragrunt.hcl` file.
   - Run the Terragrunt configuration to redeploy external DNS with metrics enabled.

## Additional Information

- **Makefile**: Contains common tasks for building, testing, and deploying the infrastructure.
- **Atlantis**: This project uses Atlantis for Terraform pull request automation, ensuring infrastructure changes are reviewed and applied consistently.

For more details on each component, refer to the individual `README.md` files located in the respective directories.

## Developer Tools

Use developer tools, start the container with:

```zsh
make docker_run
```

With in the container log into GCP.

```zsh
gcloud auth application-default login --no-launch-browser --project tcinc-dev
```

Execute TerraGrunt plan and apply.
