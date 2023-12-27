# -----------------------------------------------------------------------------
# Makefile for executing Terraform
# Version: 1.0.0
# Date: 2023-11-28
# -----------------------------------------------------------------------------

.DEFAULT_GOAL := help

ENV ?= /workspace/terraform/environments/local # Default value assumes a kubernetes context configured with name kind-local
DEVELOPER_TOOLS := gcr.io/tcinc-dev/kps/developer-tools:8bef4dd

define execute_terragrunt
	@docker run --rm --net=host -it \
		-v ~/.kube/config:/root/.kube/config \
		-v $(CURDIR):/workspace \
		$(DEVELOPER_TOOLS) \
		terragrunt --terragrunt-working-dir $(1) run-all $(2)
endef

.PHONY: help
help: ## Display available make targets
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

.PHONY: check-system
check-system: ## Check if required software for infra provisioning is installed
	@echo "Validating Software..."
	@bash -c 'docker info > /dev/null 2>&1 && echo "Docker engine is running" || echo "Error: No docker engine is running"'

.PHONY: plan
plan: ## Run terragrunt plan against the specified environment
	$(call execute_terragrunt, $(ENV), plan)

.PHONY: apply
apply: ## Run terragrunt apply against the specified environment
	$(call execute_terragrunt, $(ENV), apply)

.PHONY: destroy
destroy: ## Run terragrunt destroy against the specified environment
	$(call execute_terragrunt, $(ENV), destroy)

.PHONY: test
test: ## Test (note: this requires the docker engine running on /var/run/docker.sock)
	@docker run --rm --net=host \
		-v /var/run/docker.sock:/var/run/docker.sock \
		-v $(CURDIR):/workspace \
		$(DEVELOPER_TOOLS) \
		/bin/bash -c 'cd tests ; \
			(kind create cluster --name local && \
			rm -f go.mod go.sum && \
			go mod init kps-cluster-deployment-tests && \
			go mod edit -require k8s.io/client-go@v0.28.0-alpha.3 && \
			go mod tidy && \
			go test -v .) ; \
			kind delete cluster --name local'
