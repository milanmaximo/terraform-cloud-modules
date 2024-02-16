#!/bin/bash
set -e

# Check that all modules have consistent version requirements

echo "==================================="
echo "Version Consistency Check"
echo "==================================="
echo ""

EXPECTED_TF_VERSION=">= 1.7.0"
EXPECTED_AWS_VERSION="~> 5.30"
EXPECTED_LINODE_VERSION="~> 2.9"

INCONSISTENT_MODULES=()

for module_dir in aws/* linode/*; do
  if [ -d "$module_dir" ] && [ -f "$module_dir/main.tf" ]; then
    echo "Checking: $module_dir"

    # Check Terraform version
    TF_VERSION=$(grep -A1 'required_version' "$module_dir/main.tf" | grep -oP '"\K[^"]+' || echo "")

    if [ "$TF_VERSION" != "$EXPECTED_TF_VERSION" ]; then
      echo "  ✗ Terraform version mismatch: $TF_VERSION (expected: $EXPECTED_TF_VERSION)"
      INCONSISTENT_MODULES+=("$module_dir")
    else
      echo "  ✓ Terraform version correct"
    fi

    # Check provider versions for AWS modules
    if [[ $module_dir == aws/* ]]; then
      AWS_VERSION=$(grep -A3 'aws = {' "$module_dir/main.tf" | grep 'version' | grep -oP '"\K[^"]+' || echo "")

      if [ "$AWS_VERSION" != "$EXPECTED_AWS_VERSION" ]; then
        echo "  ✗ AWS provider version mismatch: $AWS_VERSION (expected: $EXPECTED_AWS_VERSION)"
        INCONSISTENT_MODULES+=("$module_dir")
      else
        echo "  ✓ AWS provider version correct"
      fi
    fi

    # Check provider versions for Linode modules
    if [[ $module_dir == linode/* ]]; then
      LINODE_VERSION=$(grep -A3 'linode = {' "$module_dir/main.tf" | grep 'version' | grep -oP '"\K[^"]+' || echo "")

      if [ "$LINODE_VERSION" != "$EXPECTED_LINODE_VERSION" ]; then
        echo "  ✗ Linode provider version mismatch: $LINODE_VERSION (expected: $EXPECTED_LINODE_VERSION)"
        INCONSISTENT_MODULES+=("$module_dir")
      else
        echo "  ✓ Linode provider version correct"
      fi
    fi

    echo ""
  fi
done

echo "==================================="

if [ ${#INCONSISTENT_MODULES[@]} -gt 0 ]; then
  echo "Inconsistent modules found:"
  for module in "${INCONSISTENT_MODULES[@]}"; do
    echo "  - $module"
  done
  exit 1
fi

echo "All modules have consistent versions!"
exit 0
