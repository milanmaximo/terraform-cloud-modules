# Security Policy

## Reporting a Vulnerability

If you discover a security vulnerability in these Terraform modules, please report it by creating a GitHub issue.

Please include:
- Description of the vulnerability
- Steps to reproduce
- Potential impact
- Suggested fix (if available)

## Security Best Practices

These modules follow security best practices:

### Encryption
- All data encrypted at rest by default
- KMS encryption for sensitive resources
- TLS encryption for data in transit

### Network Security
- Private subnets for workloads
- Security groups with minimal permissions
- NACLs for additional layer protection

### Access Control
- IAM roles with least privilege
- IRSA for EKS workloads
- Resource policies where applicable

### Monitoring
- CloudWatch Logs enabled
- Audit logging for control planes
- Alarms for critical metrics

### Secrets Management
- No hardcoded credentials
- Secrets Manager for sensitive data
- Automatic rotation support

## Known Limitations

- Test resources in non-production environments first
- Review all variable defaults before production use
- Customize security groups for your use case
- Implement additional security controls as needed

## Updates

Check for updates regularly to get latest security patches and improvements.
