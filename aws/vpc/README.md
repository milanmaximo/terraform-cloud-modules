# AWS VPC Terraform Module

Production-ready VPC module with multi-AZ support, public/private subnets, NAT gateways, and Internet Gateway.

## Features

- Multi-AZ VPC configuration
- Public and private subnets
- Internet Gateway for public subnets
- NAT Gateways for private subnet internet access (one per AZ)
- Customizable CIDR blocks
- Route tables and associations
- DNS support and hostnames

## Usage

```hcl
module "vpc" {
  source = "../../aws/vpc"

  name               = "production-vpc"
  cidr_block         = "10.0.0.0/16"
  availability_zones = ["us-east-1a", "us-east-1b", "us-east-1c"]

  public_subnets  = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
  private_subnets = ["10.0.11.0/24", "10.0.12.0/24", "10.0.13.0/24"]

  enable_nat_gateway   = true
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Environment = "production"
    ManagedBy   = "terraform"
  }
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| name | Name to be used on all resources | string | n/a | yes |
| cidr_block | CIDR block for the VPC | string | n/a | yes |
| availability_zones | List of availability zones | list(string) | n/a | yes |
| public_subnets | List of public subnet CIDR blocks | list(string) | [] | no |
| private_subnets | List of private subnet CIDR blocks | list(string) | [] | no |
| enable_dns_hostnames | Enable DNS hostnames in the VPC | bool | true | no |
| enable_dns_support | Enable DNS support in the VPC | bool | true | no |
| create_igw | Create Internet Gateway | bool | true | no |
| enable_nat_gateway | Enable NAT Gateway for private subnets | bool | true | no |
| tags | Tags to apply to all resources | map(string) | {} | no |

## Outputs

| Name | Description |
|------|-------------|
| vpc_id | The ID of the VPC |
| vpc_cidr_block | The CIDR block of the VPC |
| public_subnet_ids | List of public subnet IDs |
| private_subnet_ids | List of private subnet IDs |
| nat_gateway_ids | List of NAT Gateway IDs |
| internet_gateway_id | The ID of the Internet Gateway |
| public_route_table_id | ID of the public route table |
| private_route_table_ids | List of private route table IDs |

## Architecture

This module creates a production-ready VPC with:

1. **Public Subnets**: For resources that need direct internet access (load balancers, bastion hosts)
2. **Private Subnets**: For application servers, databases (access internet via NAT)
3. **NAT Gateways**: One per AZ for high availability
4. **Internet Gateway**: For public subnet internet access
5. **Route Tables**: Properly configured for public and private routing

## Cost Considerations

- NAT Gateway: ~$0.045/hour per AZ (~$32/month per NAT Gateway)
- For cost optimization, consider `enable_nat_gateway = false` in non-production environments
