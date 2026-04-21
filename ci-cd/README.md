# CI/CD Design

The repository uses GitHub Actions for pull request and branch validation.

## Stages

1. `shell-lint`
   Validates EC2 bootstrap templates with `shellcheck`.
2. `terraform-validate`
   Runs `terraform fmt -check`, `terraform init -backend=false`, and `terraform validate`.
3. `docker-build`
   Builds the local CI helper image to catch Dockerfile regressions early.

## Secrets and Permissions

- Validation jobs do not require cloud credentials
- Deployment should be implemented separately using GitHub OIDC or tightly scoped AWS credentials
- Never store AWS access keys in repository files

## Recommended Next Step

Add a separate deployment workflow gated by environment approvals and remote Terraform state once you are ready to manage live environments from GitHub.
