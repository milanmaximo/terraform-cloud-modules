# Simple Web Application Example

Complete 3-tier web application infrastructure on AWS using ECS Fargate, Application Load Balancer, and Aurora Serverless.

## Architecture

```
Internet
   |
   v
Application Load Balancer (Public Subnets)
   |
   v
ECS Fargate Service (Private Subnets)
   |
   v
Aurora Serverless PostgreSQL (Private Subnets)
```

## Components

- **VPC**: Multi-AZ setup with public and private subnets
- **ALB**: Application Load Balancer for HTTP/HTTPS traffic
- **ECS Fargate**: Containerized web application with autoscaling
- **Aurora Serverless v2**: PostgreSQL database with 0.5-2 ACU scaling

## Usage

```bash
# Initialize Terraform
terraform init

# Review the plan
terraform plan \
  -var="container_image=nginx:latest" \
  -var="database_password=YourSecurePassword123"

# Apply the configuration
terraform apply \
  -var="container_image=nginx:latest" \
  -var="database_password=YourSecurePassword123"
```

## Outputs

After deployment, you'll get:
- ALB DNS name for accessing your application
- ECS cluster and service names
- RDS cluster endpoints

## Cost Considerations

This example creates:
- 2 NAT Gateways (~$65/month)
- ECS Fargate tasks (2-10 instances)
- Aurora Serverless v2 (2 instances, 0.5-2 ACU each)
- Application Load Balancer (~$20/month)

Estimated cost: $150-300/month depending on usage.

## Cleanup

```bash
terraform destroy \
  -var="container_image=nginx:latest" \
  -var="database_password=YourSecurePassword123"
```
