# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.3.0] - 2024-03-15

### Added
- AWS Secrets Manager module with rotation and multi-region replication
- AWS KMS module with key rotation and multi-region support
- AWS ECR module with vulnerability scanning and lifecycle policies
- Comprehensive best practices documentation
- Architecture guide with reference patterns
- EditorConfig for consistent formatting
- Security policy documentation
- MIT license

### Changed
- Updated README with complete module list
- Enhanced documentation across all modules
- Improved module examples

### Security
- Added security policy and best practices
- Enhanced encryption defaults across modules

## [0.2.0] - 2024-02-20

### Added
- AWS SNS module with multiple subscription types (email, SMS, SQS, Lambda, HTTPS)
- AWS SQS module with DLQ support and CloudWatch alarms
- AWS WAF module with managed rules and rate limiting
- Linode NodeBalancer module with SSL termination
- Comprehensive testing suite with Terratest
- Examples for simple-web-app, eks-cluster, and static-website
- Makefile for common development tasks
- Validation scripts for modules and version consistency
- TFLint configuration
- Pre-commit hooks configuration
- Contributing guidelines

### Changed
- Updated README with comprehensive documentation
- Improved module documentation with cost estimates
- Enhanced architecture patterns documentation

### Fixed
- Version consistency across all modules

## [0.1.0] - 2024-01-31

### Added
- AWS VPC module with multi-AZ support
- AWS EKS module with IRSA and managed node groups
- AWS ECS Fargate module with autoscaling
- AWS RDS Aurora Serverless v2 module
- AWS ElastiCache Redis module
- AWS ALB module
- AWS CloudFront module
- AWS Lambda module with API Gateway integration
- AWS Route53 module
- AWS S3 module with versioning and encryption
- AWS IAM module
- Linode LKE module
- Linode Instances module with firewall
- Initial project structure
- Basic documentation
- .gitignore configuration

## Release Notes

### Version 0.2.0

This release adds comprehensive messaging and queueing support with AWS SNS and SQS modules, web application firewall capabilities, and significantly improved testing and development tooling.

**New Modules:**
- SNS for pub/sub messaging patterns
- SQS for queue-based processing with DLQ
- WAF for application security
- NodeBalancer for Linode load balancing

**Development Tools:**
- Makefile with common commands
- Automated validation scripts
- Pre-commit hooks for code quality
- TFLint configuration

**Documentation:**
- Complete usage examples
- Architecture patterns guide
- Cost optimization guidelines
- Testing documentation

### Version 0.1.0

Initial release with core AWS and Linode infrastructure modules for VPC networking, Kubernetes (EKS/LKE), containerization (ECS Fargate), databases (RDS Aurora), caching (ElastiCache), load balancing (ALB), CDN (CloudFront), serverless (Lambda), DNS (Route53), storage (S3), and access management (IAM).

**Key Features:**
- Production-ready Terraform modules
- Multi-AZ support for high availability
- Encryption by default
- IRSA support for EKS
- Serverless v2 for Aurora
- Comprehensive variable configurations

[Unreleased]: https://github.com/yourusername/terraform-cloud-modules/compare/v0.2.0...HEAD
[0.2.0]: https://github.com/yourusername/terraform-cloud-modules/compare/v0.1.0...v0.2.0
[0.1.0]: https://github.com/yourusername/terraform-cloud-modules/releases/tag/v0.1.0
