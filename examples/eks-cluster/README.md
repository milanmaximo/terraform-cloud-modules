# EKS Cluster Example

Production-ready Amazon EKS cluster with VPC, multiple node groups, and IRSA support.

## Architecture

- **VPC**: Multi-AZ (3 zones) with public and private subnets
- **EKS Cluster**: Kubernetes 1.29 with control plane logging
- **Node Groups**:
  - General purpose (On-Demand t3.medium instances)
  - Spot instances for cost optimization
- **IRSA**: IAM Roles for Service Accounts enabled
- **Encryption**: KMS encryption for secrets at rest

## Prerequisites

- AWS CLI configured with appropriate credentials
- kubectl installed
- AWS VPC with sufficient IP space

## Usage

```bash
# Initialize Terraform
terraform init

# Review the plan
terraform plan

# Apply the configuration
terraform apply

# Configure kubectl
aws eks update-kubeconfig --region us-east-1 --name production-eks
```

## Connecting to the Cluster

```bash
# Get cluster info
kubectl cluster-info

# Check nodes
kubectl get nodes

# Verify IRSA is enabled
kubectl get sa -n kube-system aws-node -o yaml | grep eks.amazonaws.com/role-arn
```

## Node Groups

### General Purpose
- **Type**: On-Demand
- **Instance**: t3.medium
- **Min/Max**: 2-10 nodes
- **Use**: Stable workloads, databases, stateful applications

### Spot Instances
- **Type**: Spot
- **Instances**: t3.medium, t3a.medium
- **Min/Max**: 1-10 nodes
- **Use**: Batch jobs, CI/CD, fault-tolerant workloads

## IRSA Setup

Enable pods to assume IAM roles:

```hcl
# Create IAM role for your service
module "app_irsa" {
  source = "../../aws/iam"

  role_name = "my-app-role"
  oidc_provider_arn = module.eks.oidc_provider_arn

  # ... additional configuration
}
```

## Cost Considerations

- EKS control plane: $0.10/hour (~$73/month)
- 3 NAT Gateways: ~$100/month
- EC2 instances: Varies based on node group sizing
- Spot instances can reduce costs by up to 90%

Estimated minimum cost: $200-300/month

## Cleanup

```bash
# Delete all Kubernetes resources first
kubectl delete all --all --all-namespaces

# Destroy infrastructure
terraform destroy
```

**Warning**: Ensure all LoadBalancer services and PersistentVolumes are deleted before running terraform destroy to avoid orphaned AWS resources.
