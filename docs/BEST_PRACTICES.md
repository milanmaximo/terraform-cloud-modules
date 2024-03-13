# Terraform Best Practices

Guidelines for using these modules effectively in production environments.

## Module Usage

### Version Pinning

Always pin module versions in production:

```hcl
module "vpc" {
  source = "github.com/yourusername/terraform-cloud-modules//aws/vpc?ref=v0.2.0"

  # ... configuration
}
```

### Variable Validation

Use variable validation to catch errors early:

```hcl
variable "environment" {
  type = string

  validation {
    condition     = contains(["dev", "staging", "production"], var.environment)
    error_message = "Environment must be dev, staging, or production."
  }
}
```

## State Management

### Remote State

Always use remote state with locking:

```hcl
terraform {
  backend "s3" {
    bucket         = "my-terraform-state"
    key            = "production/vpc/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "terraform-locks"
  }
}
```

### State File Security

- Enable encryption at rest
- Restrict access with IAM policies
- Enable versioning for recovery
- Never commit state files to version control

## Resource Naming

### Consistent Naming Convention

```hcl
locals {
  name_prefix = "${var.project}-${var.environment}"

  tags = {
    Project     = var.project
    Environment = var.environment
    ManagedBy   = "Terraform"
    Owner       = var.team
  }
}
```

### Naming Examples

- VPC: `production-vpc`
- EKS Cluster: `production-eks`
- RDS: `production-aurora-cluster`
- S3 Bucket: `company-production-app-data`

## Tagging Strategy

### Required Tags

All resources should have:

```hcl
tags = {
  Project     = "my-app"
  Environment = "production"
  ManagedBy   = "Terraform"
  Owner       = "platform-team"
  CostCenter  = "engineering"
}
```

### Tag Propagation

Use `default_tags` in AWS provider:

```hcl
provider "aws" {
  region = "us-east-1"

  default_tags {
    tags = {
      ManagedBy  = "Terraform"
      Repository = "terraform-cloud-modules"
    }
  }
}
```

## Security

### Least Privilege

- Use specific IAM policies, not `*` permissions
- Implement resource-based policies
- Enable MFA for sensitive operations

### Encryption

- Enable encryption by default
- Use KMS customer-managed keys for sensitive data
- Rotate encryption keys annually

### Network Security

- Use private subnets for workloads
- Implement security groups with minimal rules
- Enable VPC Flow Logs
- Use Network ACLs for defense in depth

## High Availability

### Multi-AZ Deployments

```hcl
availability_zones = [
  "us-east-1a",
  "us-east-1b",
  "us-east-1c"
]
```

### Health Checks

- Configure health checks for all load balancers
- Set appropriate thresholds
- Enable auto-recovery where possible

## Cost Optimization

### Right-Sizing

- Start with smaller instance types
- Use autoscaling to handle load
- Review CloudWatch metrics regularly

### Reserved Capacity

- Use Reserved Instances for predictable workloads
- Consider Savings Plans for flexibility
- Use Spot Instances for fault-tolerant workloads

### Resource Cleanup

- Implement lifecycle policies
- Delete unused resources
- Use Terraform to track all infrastructure

## Monitoring

### CloudWatch Alarms

Set up alarms for:
- High CPU usage (>80%)
- High memory usage (>80%)
- Disk space (>85%)
- Failed health checks
- API error rates (>1%)

### Logging

- Enable CloudWatch Logs for all services
- Set appropriate retention periods
- Export logs to S3 for long-term storage
- Use log aggregation tools

## Disaster Recovery

### Backup Strategy

- Enable automated backups
- Test restore procedures regularly
- Document recovery procedures
- Maintain offsite backups

### RTO and RPO

Define and test:
- Recovery Time Objective (RTO)
- Recovery Point Objective (RPO)
- Failover procedures
- Rollback plans

## Testing

### Test Environments

Maintain separate environments:
- Development
- Staging (production-like)
- Production

### Terraform Testing

```bash
# Validate syntax
terraform validate

# Format code
terraform fmt -recursive

# Plan changes
terraform plan

# Apply with approval
terraform apply
```

### Module Testing

Use Terratest for integration tests:

```bash
cd test
go test -v -timeout 30m
```

## Documentation

### Module Documentation

Each module should have:
- README with usage examples
- Variable descriptions
- Output descriptions
- Prerequisites
- Cost estimates

### Infrastructure Documentation

Maintain:
- Architecture diagrams
- Network topology
- DR procedures
- Runbooks for common tasks

## Version Control

### Branch Strategy

- `main` - Production-ready code
- `develop` - Integration branch
- Feature branches for changes

### Commit Messages

Use clear, descriptive messages:

```
Add EKS module with managed node groups

- Implement IRSA support
- Add multiple node group configuration
- Include cluster autoscaling
```

### Pull Requests

- Require code review
- Run automated tests
- Update documentation
- Plan changes before merging

## Continuous Integration

### Pre-commit Hooks

```bash
pre-commit install
```

Runs automatically:
- `terraform fmt`
- `terraform validate`
- `tflint`
- Generate documentation

### CI Pipeline

1. Validate Terraform syntax
2. Run security scanning
3. Execute Terratest
4. Generate plan for review
5. Apply after approval

## Common Pitfalls

### Avoid

- Hardcoding values (use variables)
- Storing secrets in code (use Secrets Manager)
- Skipping state locking
- Not using remote state
- Ignoring provider versions
- Making changes outside Terraform
- Insufficient error handling
- Poor naming conventions

### Do

- Use modules for reusability
- Pin versions
- Enable encryption
- Implement least privilege
- Tag all resources
- Use remote state with locking
- Test changes in non-production first
- Document everything
