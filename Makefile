.PHONY: help fmt validate lint test clean

help: ## Show this help message
	@echo 'Usage: make [target]'
	@echo ''
	@echo 'Available targets:'
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "  %-15s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

fmt: ## Format Terraform files
	@echo "Formatting Terraform files..."
	@terraform fmt -recursive

validate: ## Validate all modules
	@echo "Validating Terraform modules..."
	@for dir in aws/* linode/*; do \
		if [ -d "$$dir" ]; then \
			echo "Validating $$dir..."; \
			cd $$dir && terraform init -backend=false && terraform validate && cd ../..; \
		fi \
	done

lint: ## Run TFLint on all modules
	@echo "Running TFLint..."
	@tflint --init
	@tflint --recursive

test: ## Run Terratest
	@echo "Running tests..."
	@cd test && go test -v -timeout 30m

test-vpc: ## Run VPC module test
	@cd test && go test -v -timeout 30m -run TestVPCModule

test-eks: ## Run EKS module test
	@cd test && go test -v -timeout 30m -run TestEKSModule

test-s3: ## Run S3 module test
	@cd test && go test -v -timeout 30m -run TestS3Module

pre-commit: ## Run pre-commit hooks
	@echo "Running pre-commit hooks..."
	@pre-commit run --all-files

install-hooks: ## Install pre-commit hooks
	@echo "Installing pre-commit hooks..."
	@pip install pre-commit
	@pre-commit install

clean: ## Clean Terraform files
	@echo "Cleaning Terraform files..."
	@find . -type d -name ".terraform" -exec rm -rf {} +
	@find . -type f -name "terraform.tfstate*" -delete
	@find . -type f -name ".terraform.lock.hcl" -delete

init-all: ## Initialize all modules
	@echo "Initializing all modules..."
	@for dir in aws/* linode/*; do \
		if [ -d "$$dir" ]; then \
			echo "Initializing $$dir..."; \
			cd $$dir && terraform init -backend=false && cd ../..; \
		fi \
	done

docs: ## Generate documentation for all modules
	@echo "Generating documentation..."
	@terraform-docs markdown table --output-file README.md --output-mode inject aws/vpc
	@terraform-docs markdown table --output-file README.md --output-mode inject aws/eks
	@terraform-docs markdown table --output-file README.md --output-mode inject aws/rds-aurora
