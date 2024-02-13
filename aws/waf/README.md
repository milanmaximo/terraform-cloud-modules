# AWS WAF Module

Web Application Firewall with AWS managed rules, rate limiting, and geo-blocking.

## Features

- AWS Managed Rule Sets (Core, Known Bad Inputs)
- Rate limiting per IP
- IP address blocking
- Geographic blocking
- CloudWatch Logs integration
- Automatic resource association

## Usage

```hcl
module "waf" {
  source = "../../aws/waf"

  web_acl_name = "production-waf"
  scope        = "REGIONAL"  # Use "CLOUDFRONT" for CloudFront distributions

  enable_aws_managed_rules = true
  rate_limit              = 2000  # Requests per 5 minutes per IP

  blocked_ips = [
    "192.0.2.1/32",
    "198.51.100.0/24"
  ]

  blocked_countries = [
    "CN",  # China
    "RU"   # Russia
  ]

  # Associate with ALB or API Gateway
  resource_arn = module.alb.alb_arn

  enable_logging        = true
  log_destination_arn   = aws_kinesis_firehose_delivery_stream.waf_logs.arn
  redacted_fields       = ["authorization", "cookie"]

  tags = {
    Environment = "production"
  }
}
```

## AWS Managed Rule Sets

This module includes:
- **Core Rule Set**: Protection against common vulnerabilities (OWASP Top 10)
- **Known Bad Inputs**: Protection against known malicious inputs

## Rate Limiting

Default: 2000 requests per 5 minutes per IP address.
Adjust based on your traffic patterns.

## Geo-blocking

Use ISO 3166-1 alpha-2 country codes:
- US (United States)
- CN (China)
- RU (Russia)
- etc.

## Scope

- **REGIONAL**: For ALB, API Gateway, App Runner
- **CLOUDFRONT**: For CloudFront distributions (must be in us-east-1)

## Logging

WAF logs can be sent to:
- Kinesis Data Firehose
- S3 bucket
- CloudWatch Logs

## Cost

- Web ACL: $5/month
- Rules: $1/month per rule
- Requests: $0.60 per million requests
- Logging: Additional CloudWatch/S3 costs
