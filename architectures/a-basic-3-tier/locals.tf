locals {
  # Shared tags make cost tracking and resource ownership easier.
  common_tags = {
    Project      = var.project_name
    Environment  = var.environment
    ManagedBy    = "Terraform"
    Architecture = "A-Basic-3-Tier"
  }

  # Use the first two available AZs in the selected region.
  availability_zones = slice(
    data.aws_availability_zones.available.names,
    0,
    2
  )
}
