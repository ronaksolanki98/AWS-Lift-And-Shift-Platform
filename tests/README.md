# Tests

This repository currently validates infrastructure syntax and bootstrap quality through CI rather than application-level unit tests.

Current coverage:

- Shell template linting
- Terraform formatting and validation
- Dockerfile build verification

Recommended future additions:

- Terratest or kitchen-terraform for infrastructure tests
- Post-deploy smoke tests against the ALB
- Configuration policy checks with `tfsec` or `checkov`
