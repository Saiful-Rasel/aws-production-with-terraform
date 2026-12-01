# --------------------------------------------------
# Data Sources
# --------------------------------------------------

data "aws_availability_zones" "available" {
  state = "available"
}

# Use the official Canonical Ubuntu 24.04 AMI parameter.
data "aws_ssm_parameter" "ubuntu_ami" {
  name = "/aws/service/canonical/ubuntu/server/24.04/stable/current/amd64/hvm/ebs-gp3/ami-id"
}

# --------------------------------------------------
# VPC Flow Logs - CloudWatch Log Group
# --------------------------------------------------

resource "aws_cloudwatch_log_group" "vpc_flow_logs" {
  count = var.enable_flow_logs ? 1 : 0

  name              = "/aws/vpc/${var.project_name}/${var.environment}"
  retention_in_days = 30

  tags = local.common_tags
}

data "aws_iam_policy_document" "flow_logs_assume_role" {
  count = var.enable_flow_logs ? 1 : 0

  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["vpc-flow-logs.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "flow_logs" {
  count = var.enable_flow_logs ? 1 : 0

  name               = "${var.project_name}-${var.environment}-vpc-flow-logs-role"
  assume_role_policy = data.aws_iam_policy_document.flow_logs_assume_role[0].json

  tags = local.common_tags
}

data "aws_iam_policy_document" "flow_logs_permissions" {
  count = var.enable_flow_logs ? 1 : 0

  statement {
    effect = "Allow"

    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents",
      "logs:DescribeLogGroups",
      "logs:DescribeLogStreams"
    ]

    resources = [
      "${aws_cloudwatch_log_group.vpc_flow_logs[0].arn}:*"
    ]
  }
}

resource "aws_iam_role_policy" "flow_logs" {
  count = var.enable_flow_logs ? 1 : 0

  name   = "${var.project_name}-${var.environment}-vpc-flow-logs-policy"
  role   = aws_iam_role.flow_logs[0].id
  policy = data.aws_iam_policy_document.flow_logs_permissions[0].json
}

# --------------------------------------------------
# VPC Module
# --------------------------------------------------

module "vpc" {
  source = "../../modules/vpc"

  project_name = var.project_name
  environment  = var.environment

  vpc_cidr                 = var.vpc_cidr
  availability_zones       = local.availability_zones
  public_subnet_cidrs      = var.public_subnet_cidrs
  private_app_subnet_cidrs = var.private_app_subnet_cidrs
  private_db_subnet_cidrs  = var.private_db_subnet_cidrs

  enable_nat_gateway = var.enable_nat_gateway
  enable_flow_logs   = var.enable_flow_logs

  flow_logs_iam_role_arn  = var.enable_flow_logs ? aws_iam_role.flow_logs[0].arn : null
  flow_logs_log_group_arn = var.enable_flow_logs ? aws_cloudwatch_log_group.vpc_flow_logs[0].arn : null

  common_tags = local.common_tags

  depends_on = [
    aws_iam_role_policy.flow_logs
  ]
}

# --------------------------------------------------
# Security Groups Module
# --------------------------------------------------

module "security_groups" {
  source = "../../modules/security-groups"

  project_name = var.project_name
  environment  = var.environment
  vpc_id       = module.vpc.vpc_id

  common_tags = local.common_tags
}

# --------------------------------------------------
# EC2 IAM Role + SSM Module
# --------------------------------------------------

module "iam_ssm" {
  source = "../../modules/iam-ssm"

  project_name = var.project_name
  environment  = var.environment

  common_tags = local.common_tags
}

# --------------------------------------------------
# Frontend EC2 - Public Subnet
# --------------------------------------------------

module "frontend" {
  source = "../../modules/ec2"

  project_name = var.project_name
  environment  = var.environment
  role         = "frontend"

  ami_id        = data.aws_ssm_parameter.ubuntu_ami.value
  instance_type = var.instance_type

  subnet_id = module.vpc.public_subnet_ids[0]

  security_group_ids = [
    module.security_groups.frontend_security_group_id
  ]

  instance_profile_name       = module.iam_ssm.instance_profile_name
  associate_public_ip_address = true
  root_volume_size            = var.root_volume_size

  common_tags = local.common_tags
}

# --------------------------------------------------
# Backend EC2 - Private Application Subnet
# --------------------------------------------------

module "backend" {
  source = "../../modules/ec2"

  project_name = var.project_name
  environment  = var.environment
  role         = "backend"

  ami_id        = data.aws_ssm_parameter.ubuntu_ami.value
  instance_type = var.instance_type

  subnet_id = module.vpc.private_app_subnet_ids[0]

  security_group_ids = [
    module.security_groups.backend_security_group_id
  ]

  instance_profile_name       = module.iam_ssm.instance_profile_name
  associate_public_ip_address = false
  root_volume_size            = var.root_volume_size

  common_tags = local.common_tags
}

# --------------------------------------------------
# Database EC2 - Private Database Subnet
# --------------------------------------------------

module "database" {
  source = "../../modules/ec2"

  project_name = var.project_name
  environment  = var.environment
  role         = "database"

  ami_id        = data.aws_ssm_parameter.ubuntu_ami.value
  instance_type = var.instance_type

  subnet_id = module.vpc.private_db_subnet_ids[0]

  security_group_ids = [
    module.security_groups.database_security_group_id
  ]

  instance_profile_name       = module.iam_ssm.instance_profile_name
  associate_public_ip_address = false
  root_volume_size            = var.root_volume_size

  common_tags = local.common_tags
}

# --------------------------------------------------
# SSM Interface Endpoint Security Group
# --------------------------------------------------

resource "aws_security_group" "ssm_endpoints" {
  count = var.enable_ssm_vpc_endpoints ? 1 : 0

  name        = "${var.project_name}-${var.environment}-ssm-endpoints-sg"
  description = "Allow HTTPS from private EC2 instances to SSM endpoints."
  vpc_id      = module.vpc.vpc_id

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-${var.environment}-ssm-endpoints-sg"
  })
}

resource "aws_vpc_security_group_ingress_rule" "ssm_from_backend" {
  count = var.enable_ssm_vpc_endpoints ? 1 : 0

  security_group_id            = aws_security_group.ssm_endpoints[0].id
  referenced_security_group_id = module.security_groups.backend_security_group_id

  description = "HTTPS from backend EC2."
  from_port   = 443
  to_port     = 443
  ip_protocol = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "ssm_from_database" {
  count = var.enable_ssm_vpc_endpoints ? 1 : 0

  security_group_id            = aws_security_group.ssm_endpoints[0].id
  referenced_security_group_id = module.security_groups.database_security_group_id

  description = "HTTPS from database EC2."
  from_port   = 443
  to_port     = 443
  ip_protocol = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "ssm_endpoint_egress" {
  count = var.enable_ssm_vpc_endpoints ? 1 : 0

  security_group_id = aws_security_group.ssm_endpoints[0].id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
  description       = "Endpoint response traffic."
}

# --------------------------------------------------
# SSM Interface Endpoints
# --------------------------------------------------

resource "aws_vpc_endpoint" "ssm" {
  for_each = var.enable_ssm_vpc_endpoints ? toset([
    "ssm",
    "ssmmessages",
    "ec2messages"
  ]) : toset([])

  vpc_id              = module.vpc.vpc_id
  service_name        = "com.amazonaws.${var.aws_region}.${each.key}"
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true

  subnet_ids = module.vpc.private_app_subnet_ids

  security_group_ids = [
    aws_security_group.ssm_endpoints[0].id
  ]

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-${var.environment}-${each.key}-endpoint"
  })
}
