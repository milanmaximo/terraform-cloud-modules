# AWS Secrets Manager Module

Secure storage and management of secrets with automatic rotation support.

## Features

- Encrypted secret storage
- Automatic secret rotation
- Multi-region replication
- Custom KMS encryption keys
- CloudWatch alarms for failed rotations
- Resource policies
- Recovery window for deleted secrets

## Usage

### Basic Secret

```hcl
module "database_password" {
  source = "../../aws/secrets-manager"

  secret_name = "production/database/password"
  description = "RDS Aurora master password"

  secret_string = jsonencode({
    username = "admin"
    password = "ChangeMe123!"
    engine   = "postgres"
    host     = module.rds.cluster_endpoint
    port     = 5432
  })

  kms_key_id = module.kms.key_id

  tags = {
    Environment = "production"
    Database    = "aurora"
  }
}
```

### Secret with Automatic Rotation

```hcl
module "api_key" {
  source = "../../aws/secrets-manager"

  secret_name = "production/api/key"
  description = "API key with automatic rotation"

  secret_string = jsonencode({
    api_key = "initial-key-value"
  })

  enable_rotation     = true
  rotation_lambda_arn = module.rotation_lambda.function_arn
  rotation_days       = 30

  enable_rotation_alarm = true
  alarm_actions = [module.sns.topic_arn]

  tags = {
    Environment = "production"
  }
}
```

### Multi-Region Secret

```hcl
module "global_secret" {
  source = "../../aws/secrets-manager"

  secret_name = "production/global/credentials"
  description = "Globally replicated credentials"

  secret_string = jsonencode({
    username = "global_user"
    password = "SecurePassword123!"
  })

  replica_regions = [
    {
      region     = "eu-west-1"
      kms_key_id = "arn:aws:kms:eu-west-1:123456789012:key/xxx"
    },
    {
      region     = "ap-southeast-1"
      kms_key_id = "arn:aws:kms:ap-southeast-1:123456789012:key/yyy"
    }
  ]

  tags = {
    Environment = "production"
    Scope       = "global"
  }
}
```

## Secret Rotation

Automatic rotation using Lambda:

```hcl
enable_rotation     = true
rotation_lambda_arn = module.rotation_function.arn
rotation_days       = 30
```

AWS provides pre-built rotation functions for:
- RDS databases
- Redshift
- DocumentDB
- Other AWS services

Custom rotation functions can be created for third-party services.

## Secret Policy

Control access with resource policies:

```hcl
secret_policy = jsonencode({
  Version = "2012-10-17"
  Statement = [{
    Effect = "Allow"
    Principal = {
      AWS = "arn:aws:iam::123456789012:role/app-role"
    }
    Action = "secretsmanager:GetSecretValue"
    Resource = "*"
  }]
})
```

## Accessing Secrets

### From Lambda

```python
import boto3
import json

client = boto3.client('secretsmanager')
response = client.get_secret_value(SecretId='production/database/password')
secret = json.loads(response['SecretString'])
```

### From ECS/Fargate

Use `secrets` in task definition:

```hcl
secrets = [
  {
    name      = "DB_PASSWORD"
    valueFrom = module.database_password.secret_arn
  }
]
```

### From EKS with IRSA

Mount as environment variable using External Secrets Operator or AWS Secrets CSI driver.

## Recovery Window

Deleted secrets can be recovered within 7-30 days:

```hcl
recovery_window_in_days = 30
```

Set to `0` for immediate deletion (not recommended).

## Cost

- $0.40 per secret per month
- $0.05 per 10,000 API calls
- Rotation: Lambda execution costs
- Replication: Additional per-secret cost per region
