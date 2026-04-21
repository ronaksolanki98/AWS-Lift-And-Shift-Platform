variable "aws_region" {
  type        = string
  description = "AWS region for deployment."
}

variable "project_name" {
  type        = string
  description = "Project name used for tagging and naming."
}

variable "environment" {
  type        = string
  description = "Environment name such as dev, stage, or prod."
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR block for the VPC."
}

variable "public_subnet_cidrs" {
  type        = list(string)
  description = "CIDR blocks for public subnets."
}

variable "private_app_subnet_cidrs" {
  type        = list(string)
  description = "CIDR blocks for private application subnets."
}

variable "private_service_subnet_cidrs" {
  type        = list(string)
  description = "CIDR blocks for private service subnets."
}

variable "key_pair_name" {
  type        = string
  description = "Existing EC2 key pair name."
}

variable "ssh_allowed_cidr" {
  type        = string
  description = "Allowed CIDR for operator SSH access."
}

variable "domain_name" {
  type        = string
  description = "Public DNS name for the application."
}

variable "public_zone_id" {
  type        = string
  description = "Route53 hosted zone ID for the public DNS zone."
}

variable "create_route53_record" {
  type        = bool
  description = "Whether to create the Route53 alias record."
  default     = true
}

variable "artifact_bucket_name" {
  type        = string
  description = "S3 bucket name containing the application artifact."
}

variable "artifact_key" {
  type        = string
  description = "S3 object key for the application WAR artifact."
}

variable "app_config_s3_uri" {
  type        = string
  description = "Optional S3 URI for application.properties override."
  default     = ""
}

variable "db_seed_s3_uri" {
  type        = string
  description = "Optional S3 URI for SQL seed data."
  default     = ""
}

variable "db_name" {
  type        = string
  description = "Application database name."
}

variable "db_username" {
  type        = string
  description = "Application database username."
}

variable "db_password" {
  type        = string
  description = "Application database password."
  sensitive   = true
}

variable "rabbitmq_username" {
  type        = string
  description = "RabbitMQ username."
}

variable "rabbitmq_password" {
  type        = string
  description = "RabbitMQ password."
  sensitive   = true
}

variable "instance_type" {
  type        = string
  description = "Instance type for application instances."
  default     = "t3.micro"
}

variable "backend_instance_type" {
  type        = string
  description = "Instance type for backend service instances."
  default     = "t3.micro"
}
