# -----------------------------------------------------------------------------
# Makefile for executing Terraform
# Version: 1.0.0
# Date: 2023-11-28
# -----------------------------------------------------------------------------

.DEFAULT_GOAL := help

define execute_terragrunt
	@docker run --rm --net=host -it \
		-v ~/.kube/config:/root/.kube/config \
		-v $(CURDIR):/workspace gcr.io/cloud-foundation-cicd/cft/developer-tools:1.17.7 \
		terragrunt --terragrunt-working-dir $(1) run-all $(2)
endef

# Default value assumes a kubernetes context configured with name kind-test
ENV ?= /workspace/terraform/environments/test

.PHONY: help
help: ## Display available make targets
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

.PHONY: check-system
check-system: ## Check if required software for infra provisioning is installed
	@echo "Validating Software..."
	@bash -c 'docker info > /dev/null 2>&1 || echo "Error: No docker engine is not running"'

.PHONY: infra-plan
infra-plan: ## Run terragrunt plan against the specified environment
	$(call execute_terragrunt, $(ENV), plan)

.PHONY: infra-apply
infra-apply: ## Run terragrunt apply against the specified environment
	$(call execute_terragrunt, $(ENV), apply)

.PHONY: infra-destroy
infra-destroy: ## Run terragrunt destroy against the specified environment
	$(call execute_terragrunt, $(ENV), destroy)

.PHONY: test
test: ## Test (note: this requires the docker engine running on /var/run/docker.sock)
	@docker run --rm --net=host \
		-v /var/run/docker.sock:/var/run/docker.sock \
		-v $(CURDIR):/workspace \
		gcr.io/cloud-foundation-cicd/cft/developer-tools-krm:1.17.7 \
		/bin/bash -c 'cd tests ; \
		(kind create cluster --name test --config <(curl https://raw.githubusercontent.com/hashicorp/learn-terraform-deploy-nginx-kubernetes-provider/main/kind-config.yaml) && \
		rm -f go.mod go.sum && \
		go mod init kps-cluster-deployment-tests && \
		go mod edit -require k8s.io/client-go@v0.28.0-alpha.3 && \
		go mod tidy && \
		go test -v .) ; \
		kind delete cluster --name test'
