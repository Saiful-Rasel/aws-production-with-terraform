variable "project_name" {
  description = "Name of the Terraform infrastructure project."
  type        = string
  default     = "terraform-aws-production"
}

variable "aws_region" {
  description = "AWS region used for Terraform state infrastructure."
  type        = string
  default     = "ap-south-1"
}
