# Setup Guide

## Prerequisites

- AWS account with permissions for VPC, EC2, IAM, ALB, S3, Route53, and Auto Scaling
- Existing EC2 key pair name for emergency access
- `terraform >= 1.6`
- AWS CLI configured locally
- WAR artifact for the application

## 1. Prepare Configuration

Copy the example variables file:

```bash
cd infrastructure/terraform
cp terraform.tfvars.example terraform.tfvars
```

Update values for:

- VPC CIDRs and availability zones
- DNS name and Route53 zone
- Artifact bucket and key
- Database and RabbitMQ credentials
- SSH access CIDR

## 2. Prepare Artifact Storage

Upload the application WAR to S3:

```bash
aws s3 cp ROOT.war s3://YOUR_BUCKET/apps/ROOT.war
```

If needed, upload a custom `application.properties`:

```bash
aws s3 cp application.properties s3://YOUR_BUCKET/config/application.properties
```

## 3. Validate Before Apply

```bash
cd /Users/ronaksolanki/Desktop/Project-03_ Lift and Shift Application Workload to AWS
./scripts/validate.sh
```

## 4. Deploy Infrastructure

```bash
cd infrastructure/terraform
terraform init
terraform plan
terraform apply
```

## 5. Verify

- Confirm ALB target health is healthy
- Confirm Tomcat instances can download the artifact
- Confirm database, memcached, and RabbitMQ systemd services are active
- Confirm the DNS name resolves to the ALB when Route53 integration is enabled

## 6. Operate Safely

- Use SSM Session Manager where possible instead of broad SSH access
- Move Terraform state to a remote backend before team adoption
- Rotate credentials and avoid storing them in shell history or plain-text files
