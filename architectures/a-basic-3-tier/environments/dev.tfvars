project_name = "terraform-aws-production"
environment  = "dev"
aws_region   = "ap-south-1"

vpc_cidr = "10.10.0.0/16"

public_subnet_cidrs = [
  "10.10.1.0/24",
  "10.10.2.0/24"
]

private_app_subnet_cidrs = [
  "10.10.11.0/24",
  "10.10.12.0/24"
]

private_db_subnet_cidrs = [
  "10.10.21.0/24",
  "10.10.22.0/24"
]

instance_type            = "t3.micro"
root_volume_size         = 20
enable_nat_gateway       = false
enable_flow_logs         = false
enable_ssm_vpc_endpoints = true
