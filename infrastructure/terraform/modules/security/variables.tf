variable "name_prefix" {
  type        = string
  description = "Common name prefix."
}

variable "vpc_id" {
  type        = string
  description = "VPC ID."
}

variable "ssh_allowed_cidr" {
  type        = string
  description = "Operator SSH CIDR."
}
