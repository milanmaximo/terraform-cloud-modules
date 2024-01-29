# Terraform Cloud Modules

Production-ready Terraform modules for AWS and Linode infrastructure.

## Overview

This repository contains reusable, tested, and documented Terraform modules for deploying cloud infrastructure on AWS and Linode.

## Modules

### AWS
- VPC - Virtual Private Cloud with multi-AZ setup
- EKS - Elastic Kubernetes Service
- RDS Aurora - Managed PostgreSQL/MySQL clusters
- ElastiCache - Redis clusters
- ALB - Application Load Balancer
- CloudFront - CDN distribution
- Lambda - Serverless functions
- ECS Fargate - Containerized workloads
- IAM - Identity and Access Management

### Linode
- LKE - Linode Kubernetes Engine
- Instances - Compute instances
- NodeBalancer - Load balancing

## Requirements

- Terraform >= 1.7.0
- AWS provider ~> 5.30
- Linode provider ~> 2.9

## Usage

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
```

## Contributing

This is a personal project. For issues or suggestions, please open an issue.

## License

MIT
