# Lift and Shift Application Workload to AWS

Production-grade infrastructure repository for deploying a legacy Java web application to AWS using a lift-and-shift pattern. The repository standardizes provisioning, bootstrap automation, CI validation, configuration management, and documentation so the workload can be deployed consistently and maintained like a real company project.

## Project Overview

This repository provisions a classic three-tier application stack on AWS:

- Application tier: Tomcat-based Java web application deployed from a WAR artifact stored in S3
- Data tier: MariaDB, RabbitMQ, and Memcached on dedicated EC2 instances
- Delivery tier: Application Load Balancer in front of an Auto Scaling Group
- Automation tier: Terraform for infrastructure and GitHub Actions for validation

The original project was a tutorial-style collection of screenshots and loose user-data scripts. It has been refactored into a structured infrastructure repository with reusable templates, documented configuration, and a production-oriented CI flow.

## Architecture

Flow:
Developer -> GitHub -> GitHub Actions -> Terraform validation -> AWS infrastructure -> EC2 bootstrap -> Application runs behind ALB

High-level design:

```text
Developer
  |
  v
GitHub Repository
  |
  v
GitHub Actions CI
  |
  v
Terraform Apply
  |
  +--> VPC / Subnets / Routing
  +--> Security Groups
  +--> S3 Artifact Bucket
  +--> Backend EC2 (MariaDB, RabbitMQ, Memcached)
  +--> Launch Template + Auto Scaling Group
  +--> Application Load Balancer
  |
  v
Tomcat instances pull WAR + optional config from S3 and serve traffic
```

Reference diagrams:

- AWS target architecture: ![AWS target architecture](/Users/ronaksolanki/Desktop/Project-03_%20Lift%20and%20Shift%20Application%20Workload%20to%20AWS/docs/images/Project-3.png)
- Original datacenter baseline: ![Datacenter baseline](/Users/ronaksolanki/Desktop/Project-03_%20Lift%20and%20Shift%20Application%20Workload%20to%20AWS/docs/images/Before-AWS.png)

More detail is available in [docs/architecture.md](/Users/ronaksolanki/Desktop/Project-03_%20Lift%20and%20Shift%20Application%20Workload%20to%20AWS/docs/architecture.md).

## Tech Stack

- AWS: VPC, EC2, ALB, Auto Scaling, IAM, S3, Route53
- Terraform: Infrastructure as Code
- Bash: EC2 bootstrap automation
- GitHub Actions: CI validation
- Docker: Reproducible CI tool image

## Repository Structure

```text
.
├── .github/workflows/          # CI workflow definitions
├── app/                        # Application artifact contract and notes
├── ci-cd/                      # CI/CD design notes
├── configs/                    # Environment and application config templates
├── docker/                     # Docker assets used by CI/tooling
├── docs/                       # Architecture and setup documentation
├── infrastructure/
│   ├── ec2/user-data/          # Parameterized bootstrap templates
│   └── terraform/              # Root Terraform and reusable modules
├── scripts/                    # Validation and helper scripts
├── tests/                      # Test strategy and future extension point
└── README.md
```

## Setup Instructions

1. Install prerequisites: `terraform`, `aws`, `git`, and optionally `shellcheck`.
2. Copy [configs/.env.example](/Users/ronaksolanki/Desktop/Project-03_%20Lift%20and%20Shift%20Application%20Workload%20to%20AWS/configs/.env.example) into your secure local environment management workflow.
3. Copy [infrastructure/terraform/terraform.tfvars.example](/Users/ronaksolanki/Desktop/Project-03_%20Lift%20and%20Shift%20Application%20Workload%20to%20AWS/infrastructure/terraform/terraform.tfvars.example) to `terraform.tfvars` and set your values.
4. Upload the application WAR artifact to the configured S3 bucket and key.
5. If the application needs a custom `application.properties`, upload that file to S3 and set `app_config_s3_uri`.
6. Run:

```bash
cd infrastructure/terraform
terraform init
terraform plan
terraform apply
```

Full setup guidance is in [docs/setup.md](/Users/ronaksolanki/Desktop/Project-03_%20Lift%20and%20Shift%20Application%20Workload%20to%20AWS/docs/setup.md).

## How to Run Locally

This repository is infrastructure-first, not an application source repository. Local execution focuses on validation rather than serving the app:

```bash
./scripts/validate.sh
docker build -f docker/ci/Dockerfile .
```

## Deployment Steps

1. Configure AWS credentials with least privilege.
2. Create or choose the Route53 zone and DNS name.
3. Populate `terraform.tfvars`.
4. Upload the WAR artifact and optional application config file to S3.
5. Apply Terraform.
6. Verify the ALB health checks and backend service reachability.
7. Cut DNS over to the ALB output if `create_route53_record` is enabled.

## CI/CD

The GitHub Actions workflow provides:

- Shell linting for bootstrap scripts
- Terraform formatting checks
- Terraform validation
- Docker build verification for the CI tool image

Details live in [ci-cd/README.md](/Users/ronaksolanki/Desktop/Project-03_%20Lift%20and%20Shift%20Application%20Workload%20to%20AWS/ci-cd/README.md).

## Environment Variables Guide

Use [configs/.env.example](/Users/ronaksolanki/Desktop/Project-03_%20Lift%20and%20Shift%20Application%20Workload%20to%20AWS/configs/.env.example) as the source of truth for operator-managed values. Key inputs include:

- `AWS_REGION`
- `PROJECT_NAME`
- `DOMAIN_NAME`
- `PUBLIC_ZONE_ID`
- `ARTIFACT_BUCKET`
- `ARTIFACT_KEY`
- `APP_CONFIG_S3_URI`
- `DB_NAME`
- `DB_USERNAME`
- `DB_PASSWORD`
- `RABBITMQ_USERNAME`
- `RABBITMQ_PASSWORD`

Never commit real credentials, `terraform.tfstate`, or populated `.env` files.

## Security Practices

- No hardcoded secrets in committed scripts or Terraform defaults
- IAM instance profile scoped to artifact reads and SSM access
- Private subnets for backend and application tiers
- ALB is the only internet-facing entry point
- `.gitignore` excludes local secrets and Terraform state

## Future Improvements

- Replace EC2-managed stateful services with RDS, ElastiCache, and Amazon MQ
- Add remote Terraform state and state locking
- Add Packer image baking for immutable app AMIs
- Add deployment promotion workflows for dev, stage, and prod
- Add automated smoke tests after deployment
