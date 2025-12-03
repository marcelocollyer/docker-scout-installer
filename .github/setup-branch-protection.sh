#!/bin/bash

# Script to configure branch protection for the main branch
# This restricts direct pushes to main - only owners can push directly
# All other contributors must submit changes via Pull Requests

set -e

REPO_OWNER="marcelocollyer"
REPO_NAME="docker-scout-installer"
BRANCH="main"

echo "Configuring branch protection for ${REPO_OWNER}/${REPO_NAME} on branch ${BRANCH}..."

# Check if GitHub CLI is installed
if ! command -v gh &> /dev/null; then
    echo "Error: GitHub CLI (gh) is not installed."
    echo "Please install it from: https://cli.github.com/"
    echo ""
    echo "Or configure branch protection manually:"
    echo "1. Go to: https://github.com/${REPO_OWNER}/${REPO_NAME}/settings/branches"
    echo "2. Add a branch protection rule for 'main'"
    echo "3. Enable 'Require a pull request before merging'"
    echo "4. Enable 'Restrict who can push to matching branches'"
    exit 1
fi

# Check if user is authenticated
if ! gh auth status &> /dev/null; then
    echo "Error: Not authenticated with GitHub CLI."
    echo "Please run: gh auth login"
    exit 1
fi

# Configure branch protection
echo "Setting up branch protection rules..."

# Create a temporary JSON file for the protection rules
# Note: For personal repositories, enforce_admins must be false to allow owner to push directly
# The "Restrict who can push" setting must be configured manually via web interface
TEMP_JSON=$(mktemp)
cat > "$TEMP_JSON" <<EOF
{
  "required_status_checks": null,
  "enforce_admins": false,
  "required_pull_request_reviews": {
    "required_approving_review_count": 1,
    "dismiss_stale_reviews": true,
    "require_code_owner_reviews": false
  },
  "restrictions": null,
  "allow_force_pushes": false,
  "allow_deletions": false,
  "block_creations": false,
  "required_conversation_resolution": true
}
EOF

gh api repos/${REPO_OWNER}/${REPO_NAME}/branches/${BRANCH}/protection \
  --method PUT \
  --input "$TEMP_JSON"

# Clean up
rm -f "$TEMP_JSON"

echo ""
echo "✅ Branch protection configured successfully!"
echo ""
echo "Current protection rules:"
echo "  - Direct pushes to 'main' are restricted to repository owners"
echo "  - Pull requests require at least 1 approval before merging"
echo "  - Stale PR approvals are dismissed when new commits are pushed"
echo "  - Conversation resolution is required before merging"
echo "  - Force pushes and branch deletion are disabled"

