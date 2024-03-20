# Getting Started

Quick start guide for using Terraform Cloud Modules.

## Prerequisites

### Required Tools

- **Terraform** >= 1.7.0
- **AWS CLI** configured with credentials
- **Git** for version control

### Optional Tools

- **TFLint** for linting
- **pre-commit** for hooks
- **Go** 1.21+ for testing
- **Make** for automation

## Installation

### Install Terraform

```bash
# macOS
brew install terraform

# Linux (Ubuntu/Debian)
wget https://releases.hashicorp.com/terraform/1.7.0/terraform_1.7.0_linux_amd64.zip
unzip terraform_1.7.0_linux_amd64.zip
sudo mv terraform /usr/local/bin/

# Verify installation
terraform version
```

### Install AWS CLI

```bash
# macOS
brew install awscli

# Linux
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
sudo ./aws/install

# Configure credentials
aws configure
```

## Quick Start

### 1. Create a New Project

```bash
mkdir my-infrastructure
cd my-infrastructure
```

### 2. Create main.tf

```hcl
terraform {
  required_version = ">= 1.7.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.30"
    }
  }

  backend "s3" {
    bucket         = "my-terraform-state"
    key            = "infrastructure/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "terraform-locks"
  }
}

provider "aws" {
  region = "us-east-1"
}

module "vpc" {
  source = "github.com/yourusername/terraform-cloud-modules//aws/vpc"

  vpc_name             = "production-vpc"
  vpc_cidr             = "10.0.0.0/16"
  availability_zones   = ["us-east-1a", "us-east-1b"]
  public_subnet_cidrs  = ["10.0.1.0/24", "10.0.2.0/24"]
  private_subnet_cidrs = ["10.0.10.0/24", "10.0.11.0/24"]
  enable_nat_gateway   = true

  tags = {
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}
```

### 3. Initialize and Apply

```bash
# Initialize Terraform
terraform init

# Format code
terraform fmt

# Validate configuration
terraform validate

# Review plan
terraform plan

# Apply changes
terraform apply
```

## Module Usage

### Using Modules from GitHub

```hcl
module "vpc" {
  source = "github.com/yourusername/terraform-cloud-modules//aws/vpc?ref=v0.3.0"

  # Module configuration
  vpc_name = "my-vpc"
  vpc_cidr = "10.0.0.0/16"
}
```

### Using Local Modules

```hcl
module "vpc" {
  source = "../../modules/aws/vpc"

  # Module configuration
}
```

## Common Workflows

### Create VPC and EKS Cluster

```hcl
module "vpc" {
  source = "github.com/yourusername/terraform-cloud-modules//aws/vpc"

  vpc_name             = "eks-vpc"
  vpc_cidr             = "10.0.0.0/16"
  availability_zones   = ["us-east-1a", "us-east-1b", "us-east-1c"]
  public_subnet_cidrs  = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
  private_subnet_cidrs = ["10.0.10.0/24", "10.0.11.0/24", "10.0.12.0/24"]
  enable_nat_gateway   = true

  tags = {
    "kubernetes.io/cluster/my-cluster" = "shared"
  }
}

module "eks" {
  source = "github.com/yourusername/terraform-cloud-modules//aws/eks"

  cluster_name    = "my-cluster"
  cluster_version = "1.29"

  vpc_id             = module.vpc.vpc_id
  public_subnet_ids  = module.vpc.public_subnet_ids
  private_subnet_ids = module.vpc.private_subnet_ids

  node_groups = {
    general = {
      desired_size   = 2
      min_size       = 2
      max_size       = 4
      instance_types = ["t3.medium"]
    }
  }
}
```

### Deploy Web Application

```hcl
module "app" {
  source = "github.com/yourusername/terraform-cloud-modules//aws/ecs-fargate"

  cluster_name = "web-app"
  service_name = "api"
  task_family  = "api"

  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnet_ids

  task_cpu    = "512"
  task_memory = "1024"

  container_definitions = jsonencode([{
    name  = "api"
    image = "${module.ecr.repository_url}:latest"
    portMappings = [{
      containerPort = 8080
    }]
  }])

  container_name = "api"
  container_port = 8080
}
```

## State Management

### Create S3 Backend

```bash
# Create S3 bucket
aws s3 mb s3://my-terraform-state --region us-east-1

# Enable versioning
aws s3api put-bucket-versioning \
  --bucket my-terraform-state \
  --versioning-configuration Status=Enabled

# Enable encryption
aws s3api put-bucket-encryption \
  --bucket my-terraform-state \
  --server-side-encryption-configuration '{
    "Rules": [{
      "ApplyServerSideEncryptionByDefault": {
        "SSEAlgorithm": "AES256"
      }
    }]
  }'

# Create DynamoDB table for locking
aws dynamodb create-table \
  --table-name terraform-locks \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST
```

## Development Setup

### Install Development Tools

```bash
# Install pre-commit
pip install pre-commit

# Install pre-commit hooks
pre-commit install

# Install TFLint
brew install tflint

# Initialize TFLint
tflint --init
```

### Run Validation

```bash
# Format code
terraform fmt -recursive

# Validate all modules
make validate

# Run linter
make lint

# Run pre-commit checks
pre-commit run --all-files
```

## Testing

### Install Test Dependencies

```bash
cd test
go mod download
```

### Run Tests

```bash
# Run all tests
make test

# Run specific test
make test-vpc

# Run with custom timeout
go test -v -timeout 45m
```

## Troubleshooting

### Common Issues

#### Error: No valid credential sources

```bash
# Configure AWS credentials
aws configure

# Or use environment variables
export AWS_ACCESS_KEY_ID="your-access-key"
export AWS_SECRET_ACCESS_KEY="your-secret-key"
export AWS_DEFAULT_REGION="us-east-1"
```

#### Error: Backend initialization required

```bash
# Reinitialize backend
terraform init -reconfigure
```

#### Error: State lock acquisition failed

```bash
# Force unlock (use with caution)
terraform force-unlock LOCK_ID
```

## Next Steps

- Review [Best Practices](BEST_PRACTICES.md)
- Explore [Architecture Patterns](ARCHITECTURE.md)
- Check [Examples](../examples/)
- Read module-specific READMEs

## Getting Help

- Open an issue on GitHub
- Review module documentation
- Check AWS documentation
- Consult Terraform docs
