#!/bin/bash
# Script to update project dependencies and pre-commit hooks
# Usage: ./scripts/update_dependencies.sh

set -e

echo "================================================"
echo "  Updating project dependencies and pre-commit   "
echo "================================================"
echo

# Step 1: Update pre-commit hooks
echo "1. Updating pre-commit hooks..."
pre-commit autoupdate

echo "   ✓ pre-commit hooks updated"
echo

# Step 2: Update Python dependencies with Poetry
echo "2. Updating Python dependencies with Poetry..."
poetry lock --no-update  # Just update lock file without installing

echo "   ✓ Python dependencies updated"
echo

# Step 3: Export updated requirements.txt
echo "3. Exporting updated requirements.txt..."
poetry export --without-hashes -f requirements.txt -o requirements.txt

echo "   ✓ requirements.txt updated"
echo

# Step 4: Check for outdated dependencies
echo "4. Checking for outdated dependencies..."
poetry show --outdated

echo
echo "================================================"
echo "  All updates completed!                       "
echo "================================================"
echo
echo "This script updated:"
echo "  - pre-commit hooks to latest versions"
echo "  - Poetry lock file"
echo "  - requirements.txt"
echo
echo "Note: Run 'poetry install' to apply dependency updates"
