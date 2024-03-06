# AWS ECR Module

Elastic Container Registry for Docker image storage with scanning and lifecycle management.

## Features

- Encrypted image storage
- Vulnerability scanning on push
- Image tag immutability
- Lifecycle policies for image cleanup
- Cross-region replication
- Repository policies
- CloudWatch alarms for vulnerabilities

## Usage

### Basic Repository

```hcl
module "app_registry" {
  source = "../../aws/ecr"

  repository_name      = "application/api"
  image_tag_mutability = "IMMUTABLE"
  scan_on_push         = true
  encryption_type      = "KMS"
  kms_key_arn          = module.kms.key_arn

  lifecycle_policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Keep last 10 images"
        selection = {
          tagStatus     = "tagged"
          tagPrefixList = ["v"]
          countType     = "imageCountMoreThan"
          countNumber   = 10
        }
        action = {
          type = "expire"
        }
      },
      {
        rulePriority = 2
        description  = "Remove untagged images after 7 days"
        selection = {
          tagStatus   = "untagged"
          countType   = "sinceImagePushed"
          countUnit   = "days"
          countNumber = 7
        }
        action = {
          type = "expire"
        }
      }
    ]
  })

  enable_scan_findings_alarm = true
  scan_findings_threshold    = 0
  alarm_actions = [module.sns.topic_arn]

  tags = {
    Environment = "production"
    Application = "api"
  }
}
```

### Multi-Region Replication

```hcl
module "global_registry" {
  source = "../../aws/ecr"

  repository_name = "application/web"
  scan_on_push    = true

  replication_destinations = [
    {
      region      = "eu-west-1"
      registry_id = data.aws_caller_identity.current.account_id
    },
    {
      region      = "ap-southeast-1"
      registry_id = data.aws_caller_identity.current.account_id
    }
  ]

  tags = {
    Environment = "production"
    Scope       = "global"
  }
}
```

### Cross-Account Access

```hcl
module "shared_registry" {
  source = "../../aws/ecr"

  repository_name = "shared/base-images"

  repository_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowPull"
        Effect = "Allow"
        Principal = {
          AWS = [
            "arn:aws:iam::111111111111:root",
            "arn:aws:iam::222222222222:root"
          ]
        }
        Action = [
          "ecr:GetDownloadUrlForLayer",
          "ecr:BatchGetImage",
          "ecr:BatchCheckLayerAvailability"
        ]
      }
    ]
  })

  tags = {
    Purpose = "shared-base-images"
  }
}
```

## Lifecycle Policies

Automatically clean up old images:

```json
{
  "rules": [
    {
      "rulePriority": 1,
      "description": "Keep last 20 production images",
      "selection": {
        "tagStatus": "tagged",
        "tagPrefixList": ["prod-"],
        "countType": "imageCountMoreThan",
        "countNumber": 20
      },
      "action": { "type": "expire" }
    }
  ]
}
```

## Image Scanning

Enhanced scanning with AWS Inspector:
- CVE identification
- Operating system package vulnerabilities
- Programming language library vulnerabilities
- Severity scores (Critical, High, Medium, Low)

Results available in ECR console and EventBridge.

## Image Tag Immutability

Prevent tag overwrites:

```hcl
image_tag_mutability = "IMMUTABLE"
```

Once pushed, a tag cannot be changed. Recommended for production.

## Pushing Images

```bash
# Login to ECR
aws ecr get-login-password --region us-east-1 | \
  docker login --username AWS --password-stdin \
  123456789012.dkr.ecr.us-east-1.amazonaws.com

# Tag image
docker tag myapp:latest \
  123456789012.dkr.ecr.us-east-1.amazonaws.com/application/api:v1.0.0

# Push image
docker push \
  123456789012.dkr.ecr.us-east-1.amazonaws.com/application/api:v1.0.0
```

## Pulling Images

### From ECS/Fargate
Automatic with task execution role.

### From EKS
Use IRSA with ECR permissions:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "ecr:GetDownloadUrlForLayer",
        "ecr:BatchGetImage",
        "ecr:BatchCheckLayerAvailability"
      ],
      "Resource": "*"
    }
  ]
}
```

## Cost

- Storage: $0.10 per GB/month
- Data transfer: Standard AWS rates
- Scanning: Included with Enhanced Scanning
- Replication: Data transfer costs apply
