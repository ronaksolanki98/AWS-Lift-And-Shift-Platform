variable "name_prefix" {
  type        = string
  description = "Common name prefix."
}

variable "vpc_cidr" {
  type        = string
  description = "VPC CIDR."
}

variable "public_subnet_cidrs" {
  type        = list(string)
  description = "Public subnet CIDRs."
}

variable "private_app_subnet_cidrs" {
  type        = list(string)
  description = "Private app subnet CIDRs."
}

variable "private_service_subnet_cidrs" {
  type        = list(string)
  description = "Private service subnet CIDRs."
}

variable "availability_zones" {
  type        = list(string)
  description = "Availability zones to distribute subnets across."
}
