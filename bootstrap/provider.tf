provider "aws" {
  region = var.aws_region

  # Apply common metadata to resources created by this project.
  default_tags {
    tags = {
      Project     = var.project_name
      ManagedBy   = "Terraform"
      Component   = "Bootstrap"
      Environment = "Shared"
    }
  }
}
