# AWS EKS Terraform Module

Production-ready Amazon EKS (Elastic Kubernetes Service) module with managed node groups, IRSA, and advanced networking.

## Features

- EKS cluster with configurable Kubernetes version (1.28-1.29)
- Managed node groups with auto-scaling
- IAM Roles for Service Accounts (IRSA) via OIDC
- Control plane logging to CloudWatch
- Secrets encryption with KMS
- Private and public API endpoint options
- Security groups and network isolation
- Multiple node groups with different configurations

## Usage

```hcl
module "eks" {
  source = "../../aws/eks"

  cluster_name    = "production-eks"
  cluster_version = "1.29"

  vpc_id             = module.vpc.vpc_id
  public_subnet_ids  = module.vpc.public_subnet_ids
  private_subnet_ids = module.vpc.private_subnet_ids

  endpoint_private_access = true
  endpoint_public_access  = true

  node_groups = {
    general = {
      desired_size   = 3
      min_size       = 2
      max_size       = 5
      instance_types = ["t3.large"]
      capacity_type  = "ON_DEMAND"
      disk_size      = 50
      labels = {
        workload = "general"
      }
      taints = []
      tags   = {}
    }

    spot = {
      desired_size   = 2
      min_size       = 1
      max_size       = 10
      instance_types = ["t3.large", "t3a.large"]
      capacity_type  = "SPOT"
      disk_size      = 50
      labels = {
        workload = "batch"
      }
      taints = [{
        key    = "workload"
        value  = "batch"
        effect = "NoSchedule"
      }]
      tags = {}
    }
  }

  enable_irsa = true

  tags = {
    Environment = "production"
    ManagedBy   = "terraform"
  }
}
```

## Requirements

- Terraform >= 1.7.0
- AWS provider ~> 5.30
- VPC with public and private subnets

## IRSA (IAM Roles for Service Accounts)

When `enable_irsa = true`, the module creates an OIDC provider that allows Kubernetes service accounts to assume IAM roles.

Example service account with IAM role:

```hcl
resource "aws_iam_role" "app_role" {
  name = "app-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRoleWithWebIdentity"
      Effect = "Allow"
      Principal = {
        Federated = module.eks.oidc_provider_arn
      }
      Condition = {
        StringEquals = {
          "${replace(module.eks.cluster_oidc_issuer_url, "https://", "")}:sub" = "system:serviceaccount:default:app-sa"
        }
      }
    }]
  })
}
```

## Node Group Configuration

Each node group can be configured with:
- **desired_size**, **min_size**, **max_size**: Auto-scaling configuration
- **instance_types**: List of EC2 instance types
- **capacity_type**: `ON_DEMAND` or `SPOT`
- **disk_size**: Root volume size in GB
- **labels**: Kubernetes labels
- **taints**: Kubernetes taints for pod scheduling

## Connecting to the Cluster

```bash
aws eks update-kubeconfig --name production-eks --region us-east-1
kubectl get nodes
```

## Cost Considerations

- EKS Control Plane: $0.10/hour (~$73/month)
- Worker Nodes: Based on EC2 instance pricing
- NAT Gateway: Required for private subnets (~$32/month per AZ)
- Use SPOT instances for non-critical workloads (60-90% cost savings)
