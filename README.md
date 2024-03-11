# Terraform Cloud Modules

Production-ready Terraform modules for AWS and Linode infrastructure.

## Overview

This repository contains reusable, tested, and documented Terraform modules for deploying cloud infrastructure on AWS and Linode.

## Modules

### AWS
- **VPC** - Virtual Private Cloud with multi-AZ setup
- **EKS** - Elastic Kubernetes Service with IRSA
- **ECS Fargate** - Containerized workloads with autoscaling
- **RDS Aurora** - Serverless v2 PostgreSQL/MySQL clusters
- **ElastiCache** - Redis 7.1 replication groups
- **ALB** - Application Load Balancer
- **CloudFront** - Global CDN distribution
- **Lambda** - Serverless functions with API Gateway
- **Route53** - DNS management and routing
- **S3** - Object storage with encryption and versioning
- **IAM** - Identity and Access Management
- **WAF** - Web Application Firewall with managed rules
- **SNS** - Simple Notification Service for pub/sub
- **SQS** - Simple Queue Service with DLQ support
- **Secrets Manager** - Secrets storage with rotation
- **KMS** - Key Management Service for encryption
- **ECR** - Container registry with vulnerability scanning

### Linode
- **LKE** - Linode Kubernetes Engine
- **Instances** - Compute instances with firewall
- **NodeBalancer** - Load balancing with SSL termination

## Requirements

- Terraform >= 1.7.0
- AWS provider ~> 5.30
- Linode provider ~> 2.9

## Quick Start

```hcl
# Example: Deploy a VPC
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
  }
}
```

See individual module READMEs for detailed usage examples.

## Examples

See `examples/` directory for complete usage examples:
- `simple-web-app/` - Basic 3-tier application
- `eks-cluster/` - Full EKS setup with VPC
- `static-website/` - CloudFront + S3 CDN

## Testing

Modules are tested with Terratest. Run tests:

```bash
cd test
go test -v -timeout 30m

# Run specific test
go test -v -timeout 30m -run TestVPCModule
```

## Development

### Code Quality Tools

- **Terraform Format**: `terraform fmt -recursive`
- **Terraform Validate**: `terraform validate`
- **TFLint**: `tflint --recursive`
- **Pre-commit Hooks**: Install with `pre-commit install`

### Pre-commit Hooks

Install and use pre-commit hooks for automatic validation:

```bash
pip install pre-commit
pre-commit install
pre-commit run --all-files
```

## Module Standards

All modules follow these standards:
- Terraform >= 1.7.0 compatibility
- Consistent file structure (main.tf, variables.tf, outputs.tf, README.md)
- Comprehensive variable descriptions
- Example usage in README
- Tagged outputs
- Security best practices

## Architecture Patterns

### Multi-AZ Deployment
All AWS modules support multi-availability zone deployments for high availability.

### Security by Default
- Encryption at rest enabled by default
- Private subnets for workloads
- Security groups with minimal permissions
- IAM roles with least privilege

### Cost Optimization
- Spot instance support in ECS
- Aurora Serverless v2 auto-scaling
- Single NAT gateway option for dev environments

## Contributing

This is a personal project, but feedback is welcome. See [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

## License

MIT
