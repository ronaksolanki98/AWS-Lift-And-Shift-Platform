# Terraform

The Terraform root module provisions the AWS network, security boundaries, shared artifact bucket, backend EC2 instances, and application delivery components needed for this lift-and-shift deployment.

## Contents

- `versions.tf`: Terraform and provider constraints
- `providers.tf`: AWS provider and data sources
- `variables.tf`: Operator inputs
- `main.tf`: Root composition of modules and AWS resources
- `outputs.tf`: Useful deployment outputs
- `modules/`: Reusable network and security modules

Use `terraform.tfvars.example` as your starting point and keep real values out of version control.
