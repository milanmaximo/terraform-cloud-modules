# Contributing Guidelines

Thank you for your interest in this project. This is a personal portfolio project, but suggestions and feedback are welcome.

## Reporting Issues

If you find a bug or have a suggestion:
1. Check if the issue already exists
2. Open a new issue with a clear description
3. Include relevant context (Terraform version, provider versions, etc.)

## Code Style

This project follows these conventions:
- **Terraform**: Standard formatting (`terraform fmt`)
- **Variables**: snake_case naming
- **Files**: Standard structure (main.tf, variables.tf, outputs.tf, README.md)
- **Documentation**: All variables and outputs must be documented

## Module Structure

Each module should contain:
```
module-name/
├── main.tf           # Main resources
├── variables.tf      # Input variables with descriptions
├── outputs.tf        # Output values with descriptions
└── README.md         # Usage documentation
```

## Testing

Before submitting changes:
1. Run `terraform fmt -recursive`
2. Run `terraform validate` in each module
3. Run `tflint --recursive` if available
4. Test module with real infrastructure (if possible)

## Pre-commit Hooks

Install pre-commit hooks:
```bash
pip install pre-commit
pre-commit install
```

This will automatically:
- Format Terraform code
- Validate configurations
- Generate documentation
- Run linting

## Commit Messages

Use clear, descriptive commit messages:
- Good: "Add EKS module with managed node groups"
- Bad: "Update files"

## Version Compatibility

All modules should maintain compatibility with:
- Terraform >= 1.7.0
- AWS Provider ~> 5.30
- Linode Provider ~> 2.9

## Questions

For questions or discussions, please open an issue.
