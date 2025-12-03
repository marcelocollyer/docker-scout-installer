# Branch Protection Configuration

This repository should be configured to protect the `main` branch. Only repository owners can push directly to `main`. All other contributors must submit changes via Pull Requests.

**Note**: Branch protection for private repositories requires a GitHub Pro, Team, or Enterprise account. For free accounts, you can either:
- Make the repository public (if appropriate)
- Upgrade to GitHub Pro
- Use manual enforcement (rely on team discipline and code review practices)

## Current Protection Rules

- ✅ Pull requests require at least 1 approval before merging
- ✅ Stale PR approvals are dismissed when new commits are pushed
- ✅ Conversation resolution is required before merging
- ✅ Force pushes and branch deletion are disabled
- ⚠️ **Note**: For personal repositories, "Restrict who can push" must be configured manually via web interface to restrict direct pushes to owners only

## How to Configure (Repository Owner)

To configure branch protection for this repository:

1. Go to the repository on GitHub
2. Navigate to **Settings** → **Branches**
3. Under **Branch protection rules**, click **Add rule** or edit the existing rule for `main`
4. Configure the following settings:
   - ✅ **Require a pull request before merging**
     - ✅ Require approvals: 1 (or more as needed)
     - ✅ Dismiss stale pull request approvals when new commits are pushed
   - ✅ **Restrict who can push to matching branches**
     - Only allow repository owners/admins
   - ✅ **Do not allow bypassing the above settings** (optional but recommended)
   - ✅ **Require status checks to pass before merging** (optional, if you add CI)
   - ✅ **Require conversation resolution before merging** (optional)

5. Click **Create** or **Save changes**

## For Contributors

If you want to contribute to this project:

1. Fork the repository
2. Create a new branch from `main`
3. Make your changes
4. Push your branch to your fork
5. Open a Pull Request targeting the `main` branch
6. Wait for review and approval
7. Once approved, a maintainer will merge your PR

## Automated Setup: Using the Setup Script

The easiest way to configure branch protection is using the provided script:

```bash
# Make sure you're authenticated with GitHub CLI
gh auth login

# Run the setup script
./.github/setup-branch-protection.sh
```

This script will:
- Check if GitHub CLI is installed
- Verify authentication
- Configure all branch protection rules automatically

**Important**: If you get a 403 error, it means your repository is private and you need a GitHub Pro account. For free accounts, you'll need to configure branch protection manually via the web interface (see below) or make the repository public.

## Manual Setup: Using GitHub CLI

If you prefer to run the command manually:

```bash
gh api repos/marcelocollyer/docker-scout-installer/branches/main/protection \
  --method PUT \
  --field required_status_checks=null \
  --field enforce_admins=true \
  --field required_pull_request_reviews='{"required_approving_review_count":1,"dismiss_stale_reviews":true,"require_code_owner_reviews":false}' \
  --field restrictions=null \
  --field allow_force_pushes=false \
  --field allow_deletions=false \
  --field required_conversation_resolution=true
```

## Manual Setup: Using GitHub Web Interface

If you don't have GitHub CLI installed:

1. Go to: https://github.com/marcelocollyer/docker-scout-installer/settings/branches
2. Click **Add rule** or edit existing rule for `main`
3. Configure the following settings:
   - ✅ **Require a pull request before merging**
     - ✅ Require approvals: 1
     - ✅ Dismiss stale pull request approvals when new commits are pushed
   - ✅ **Restrict who can push to matching branches**
     - Only allow repository owners/admins
   - ✅ **Require conversation resolution before merging**
   - ✅ **Do not allow force pushes**
   - ✅ **Do not allow deletions**
4. Click **Create** or **Save changes**

