# Architecture

## Overview

This repository deploys a legacy Java application to AWS using a lift-and-shift model with improved operational hygiene. The target design keeps the application behavior familiar while standardizing networking, bootstrap automation, and release handling.

## Logical Flow

```mermaid
flowchart LR
    A["Developer"] --> B["GitHub Repository"]
    B --> C["GitHub Actions Validation"]
    C --> D["Terraform Apply"]
    D --> E["AWS VPC"]
    E --> F["Application Load Balancer"]
    E --> G["Auto Scaling Group (Tomcat EC2)"]
    E --> H["MariaDB EC2"]
    E --> I["Memcached EC2"]
    E --> J["RabbitMQ EC2"]
    G --> K["S3 WAR Artifact"]
    F --> G
    G --> H
    G --> I
    G --> J
```

## Network Model

- Public subnets host the Application Load Balancer and NAT gateway
- Private application subnets host Tomcat instances
- Private service subnets host MariaDB, Memcached, and RabbitMQ
- Security groups restrict east-west traffic to explicit ports only

## Deployment Model

- Terraform provisions the infrastructure
- EC2 bootstrap templates install required packages and configure services
- The application tier pulls a prebuilt WAR from S3 during startup
- Route53 can optionally point a public DNS record to the ALB

## Design Decisions

- EC2 remains the compute primitive because the workload is explicitly lift-and-shift
- Bootstrap scripts are parameterized templates instead of hardcoded shell files
- Artifact storage is decoupled from instance images through S3
- CI validates structure and syntax before any cloud changes are made

## Production Readiness Notes

- Backends are placed in private subnets
- Application instances use an IAM role instead of static AWS credentials
- Secrets are injected through Terraform variables and operator-managed files
- The repository cleanly separates docs, configs, infrastructure, and automation
