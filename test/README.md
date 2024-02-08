# Terratest Suite

Automated integration tests for Terraform modules using Terratest.

## Prerequisites

- Go 1.21 or later
- AWS credentials configured
- Terraform installed

## Running Tests

```bash
# Install dependencies
go mod download

# Run all tests
go test -v -timeout 30m

# Run specific test
go test -v -timeout 30m -run TestVPCModule

# Run tests in parallel
go test -v -timeout 45m -parallel 4
```

## Test Structure

- `vpc_test.go` - VPC module tests
- `eks_test.go` - EKS cluster tests
- `s3_test.go` - S3 bucket tests

## Environment Variables

Set these before running tests:

```bash
export AWS_REGION=us-east-1
export AWS_PROFILE=your-profile
```

## Cost Warning

These tests create real AWS resources that incur costs:
- VPC: NAT Gateways (~$0.045/hour)
- EKS: Control plane (~$0.10/hour)
- S3: Minimal storage costs

Always ensure tests complete cleanup by running `terraform destroy`.

## CI/CD Integration

Tests can be integrated with GitHub Actions:

```yaml
- name: Run Tests
  run: |
    cd test
    go test -v -timeout 30m
  env:
    AWS_ACCESS_KEY_ID: ${{ secrets.AWS_ACCESS_KEY_ID }}
    AWS_SECRET_ACCESS_KEY: ${{ secrets.AWS_SECRET_ACCESS_KEY }}
```
