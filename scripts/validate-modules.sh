#!/bin/bash
set -e

# Validate all Terraform modules

echo "==================================="
echo "Terraform Module Validation"
echo "==================================="
echo ""

FAILED_MODULES=()
SUCCESS_COUNT=0
FAILED_COUNT=0

for module_dir in aws/* linode/*; do
  if [ -d "$module_dir" ] && [ -f "$module_dir/main.tf" ]; then
    echo "Validating: $module_dir"

    cd "$module_dir"

    # Initialize without backend
    if terraform init -backend=false > /dev/null 2>&1; then
      # Validate
      if terraform validate > /dev/null 2>&1; then
        echo "✓ $module_dir validated successfully"
        SUCCESS_COUNT=$((SUCCESS_COUNT + 1))
      else
        echo "✗ $module_dir validation failed"
        FAILED_MODULES+=("$module_dir")
        FAILED_COUNT=$((FAILED_COUNT + 1))
      fi
    else
      echo "✗ $module_dir initialization failed"
      FAILED_MODULES+=("$module_dir")
      FAILED_COUNT=$((FAILED_COUNT + 1))
    fi

    cd - > /dev/null
    echo ""
  fi
done

echo "==================================="
echo "Summary:"
echo "  Success: $SUCCESS_COUNT"
echo "  Failed:  $FAILED_COUNT"

if [ $FAILED_COUNT -gt 0 ]; then
  echo ""
  echo "Failed modules:"
  for module in "${FAILED_MODULES[@]}"; do
    echo "  - $module"
  done
  exit 1
fi

echo "==================================="
echo "All modules validated successfully!"
exit 0
