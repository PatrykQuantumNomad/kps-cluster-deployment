# -----------------------------------------------------------------------------
# Makefile for executing Terraform
# Version: 1.0.0
# Date: 2023-11-28
# -----------------------------------------------------------------------------

# VARIABLES

# Use bash shell
SHELL := /usr/bin/env bash

# Root directory
ROOT := ${CURDIR}

# Env dirs
ENV_DIR ?= $(ROOT)/terraform/environments/local

# Terraform minimal version to use with this deployment
TF_MIN_VERSION := "1.5.2"

# FUNCTIONS

# To execute terragrunt commands against folders
define execute_terragrunt
	@terragrunt --terragrunt-working-dir $(1) run-all $(2)
endef

.DEFAULT_GOAL := help

# Help target to display available commands
.PHONY: help
help:
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

# Validate Terraform version
.PHONY: validate-tf-version
validate-tf-version: ## Checks if correct terraform version is set.
	@echo "Validating Terraform Version..."
	@bash -c '[[ "$$(terraform version | head -n 1)" == *"${TF_MIN_VERSION}"* ]] || { echo "Error: Terraform version ${TF_MIN_VERSION} is required."; exit 1; }'

.PHONY: infra-plan
infra-plan: ## Run terragrunt plan against the specified environment. Usage: `make infra-plan`
	$(call execute_terragrunt, $(ENV_DIR), plan)

.PHONY: infra-apply
infra-apply: ## Run terragrunt apply against the specified environment. Usage: `make infra-apply`
	$(call execute_terragrunt, $(ENV_DIR), apply)

.PHONY: infra-destroy
infra-destroy: ## Run terragrunt destroy against the specified environment. Usage: `make infra-destroy`
	$(call execute_terragrunt, $(ENV_DIR), destroy)
