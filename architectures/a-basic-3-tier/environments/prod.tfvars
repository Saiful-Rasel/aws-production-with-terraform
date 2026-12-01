project_name = "terraform-aws-production"
environment  = "prod"
aws_region   = "ap-south-1"

vpc_cidr = "10.20.0.0/16"

public_subnet_cidrs = [
  "10.20.1.0/24",
  "10.20.2.0/24"
]

private_app_subnet_cidrs = [
  "10.20.11.0/24",
  "10.20.12.0/24"
]

private_db_subnet_cidrs = [
  "10.20.21.0/24",
  "10.20.22.0/24"
]

instance_type            = "t3.small"
root_volume_size         = 20
enable_nat_gateway       = false
enable_flow_logs         = true
enable_ssm_vpc_endpoints = true
