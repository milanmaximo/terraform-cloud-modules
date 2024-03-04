# AWS KMS Module

Key Management Service for encryption key creation and management.

## Features

- Symmetric and asymmetric keys
- Automatic key rotation
- Multi-region keys
- Key aliases
- Grants for temporary permissions
- Custom key policies
- CloudWatch alarms

## Usage

### Basic Encryption Key

```hcl
module "application_key" {
  source = "../../aws/kms"

  description         = "Application data encryption key"
  alias_name          = "application/data"
  enable_key_rotation = true

  key_administrators = [
    "arn:aws:iam::123456789012:role/admin-role"
  ]

  key_users = [
    "arn:aws:iam::123456789012:role/application-role"
  ]

  key_service_users = [
    "s3.amazonaws.com",
    "rds.amazonaws.com"
  ]

  tags = {
    Environment = "production"
    Purpose     = "application-encryption"
  }
}
```

### Multi-Region Key

```hcl
module "global_key" {
  source = "../../aws/kms"

  description         = "Multi-region encryption key"
  alias_name          = "global/encryption"
  multi_region        = true
  enable_key_rotation = true

  key_administrators = [
    "arn:aws:iam::123456789012:role/admin-role"
  ]

  tags = {
    Environment = "production"
    Scope       = "global"
  }
}
```

### Custom Key Policy

```hcl
module "custom_policy_key" {
  source = "../../aws/kms"

  description = "Key with custom policy"
  alias_name  = "custom/policy"

  key_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "Enable IAM policies"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::123456789012:root"
        }
        Action   = "kms:*"
        Resource = "*"
      },
      {
        Sid    = "Allow CloudWatch Logs"
        Effect = "Allow"
        Principal = {
          Service = "logs.amazonaws.com"
        }
        Action = [
          "kms:Encrypt",
          "kms:Decrypt",
          "kms:ReEncrypt*",
          "kms:GenerateDataKey*",
          "kms:CreateGrant",
          "kms:DescribeKey"
        ]
        Resource = "*"
      }
    ]
  })

  tags = {
    Environment = "production"
  }
}
```

## Key Rotation

Automatic annual rotation (recommended):

```hcl
enable_key_rotation = true
```

AWS rotates the key material annually while keeping the same key ID.

## Key Aliases

Aliases provide friendly names:

```hcl
alias_name = "application/database"
```

Use aliases in Terraform resources:
```hcl
kms_key_id = "alias/application/database"
```

## Grants

Temporary, token-based permissions:

```hcl
grants = [
  {
    grantee_principal     = "arn:aws:iam::123456789012:role/lambda-role"
    operations            = ["Decrypt", "DescribeKey"]
    retiring_principal    = ""
    encryption_context_equals = {}
    encryption_context_subset = {}
    grant_creation_tokens = []
  }
]
```

## Key Types

### Symmetric (default)
- Single key for encryption and decryption
- AES-256 encryption
- Most cost-effective

### Asymmetric
- Public/private key pairs
- For digital signatures or encryption outside AWS
- RSA or ECC algorithms

```hcl
key_usage                = "SIGN_VERIFY"
customer_master_key_spec = "RSA_4096"
```

## Service Integration

KMS integrates with:
- S3 (encryption at rest)
- RDS/Aurora (database encryption)
- EBS (volume encryption)
- Secrets Manager (secret encryption)
- Lambda (environment variables)
- CloudWatch Logs (log encryption)
- SNS/SQS (message encryption)

## Deletion Protection

Keys have deletion window (7-30 days):

```hcl
deletion_window_in_days = 30
```

During this period, key is disabled but can be recovered.

## Cost

- $1/month per key
- $0.03 per 10,000 requests
- Multi-region keys: $1/month per region
- ECC keys: $1/month
- RSA keys: $1/month

Free tier: 20,000 requests/month
