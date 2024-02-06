# Static Website Example

CloudFront CDN with S3 origin for static website hosting with custom domain and SSL.

## Architecture

```
User Request
    |
    v
Route53 (DNS)
    |
    v
CloudFront (CDN) + ACM SSL Certificate
    |
    v
S3 Bucket (Static Files)
```

## Features

- Global CDN with CloudFront
- HTTPS with custom domain
- S3 for static file hosting
- Route53 DNS management
- Gzip compression
- Custom error pages

## Prerequisites

1. **Domain**: You must own a domain and have Route53 hosted zone
2. **SSL Certificate**: ACM certificate in **us-east-1** region for CloudFront
   ```bash
   aws acm request-certificate \
     --domain-name example.com \
     --validation-method DNS \
     --region us-east-1
   ```

## Usage

```bash
# Initialize Terraform
terraform init

# Review the plan
terraform plan \
  -var="domain_name=example.com" \
  -var="acm_certificate_arn=arn:aws:acm:us-east-1:123456789012:certificate/xxx"

# Apply the configuration
terraform apply \
  -var="domain_name=example.com" \
  -var="acm_certificate_arn=arn:aws:acm:us-east-1:123456789012:certificate/xxx"
```

## Uploading Content

```bash
# Upload files to S3
aws s3 sync ./website-files/ s3://example.com/

# Invalidate CloudFront cache
aws cloudfront create-invalidation \
  --distribution-id E1234ABCD \
  --paths "/*"
```

## Example Website Structure

```
website-files/
├── index.html
├── error.html
├── css/
│   └── styles.css
├── js/
│   └── app.js
└── images/
    └── logo.png
```

## Cost Considerations

- **S3 Storage**: ~$0.023 per GB/month
- **CloudFront**: ~$0.085 per GB for first 10TB
- **Route53**: $0.50 per hosted zone/month
- **ACM**: Free

Estimated cost for low-traffic site: $5-20/month

## Performance

- **Global Edge Locations**: 400+ locations worldwide
- **Cache TTL**: 1 hour default, 24 hours max
- **Compression**: Automatic gzip compression
- **IPv6**: Enabled by default

## Security

- **HTTPS Only**: Redirects HTTP to HTTPS
- **TLS 1.2+**: Minimum protocol version
- **S3 Bucket Policy**: Private bucket, CloudFront only access

## Cleanup

```bash
# Empty S3 bucket first
aws s3 rm s3://example.com --recursive

# Destroy infrastructure
terraform destroy \
  -var="domain_name=example.com" \
  -var="acm_certificate_arn=arn:aws:acm:us-east-1:123456789012:certificate/xxx"
```
