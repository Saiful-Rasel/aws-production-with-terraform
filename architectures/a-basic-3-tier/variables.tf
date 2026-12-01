variable "project_name" {
  description = "Project name used in resource naming."
  type        = string
}

variable "environment" {
  description = "Deployment environment."
  type        = string

  validation {
    condition     = contains(["dev", "prod"], var.environment)
    error_message = "Environment must be dev or prod."
  }
}

variable "aws_region" {
  description = "AWS deployment region."
  type        = string
}

variable "vpc_cidr" {
  description = "VPC IPv4 CIDR."
  type        = string
}

variable "public_subnet_cidrs" {
  description = "Public subnet CIDRs for two AZs."
  type        = list(string)

  validation {
    condition     = length(var.public_subnet_cidrs) == 2
    error_message = "Exactly two public subnet CIDRs are required."
  }
}

variable "private_app_subnet_cidrs" {
  description = "Private application subnet CIDRs for two AZs."
  type        = list(string)

  validation {
    condition     = length(var.private_app_subnet_cidrs) == 2
    error_message = "Exactly two private app subnet CIDRs are required."
  }
}

variable "private_db_subnet_cidrs" {
  description = "Private database subnet CIDRs for two AZs."
  type        = list(string)

  validation {
    condition     = length(var.private_db_subnet_cidrs) == 2
    error_message = "Exactly two private DB subnet CIDRs are required."
  }
}

variable "enable_nat_gateway" {
  description = "Whether to create NAT Gateways for private app subnets."
  type        = bool
  default     = false
}

variable "enable_flow_logs" {
  description = "Whether to enable VPC Flow Logs."
  type        = bool
  default     = false
}

variable "enable_ssm_vpc_endpoints" {
  description = "Whether to create SSM interface endpoints for private EC2 management."
  type        = bool
  default     = true
}

variable "instance_type" {
  description = "EC2 instance type for all three tiers."
  type        = string
  default     = "t3.micro"
}

variable "root_volume_size" {
  description = "Encrypted EC2 root volume size in GiB."
  type        = number
  default     = 20

  validation {
    condition     = var.root_volume_size >= 8
    error_message = "Root volume size must be at least 8 GiB."
  }
}
