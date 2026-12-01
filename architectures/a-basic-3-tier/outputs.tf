output "vpc_id" {
  description = "Architecture A VPC ID."
  value       = module.vpc.vpc_id
}

output "public_subnet_ids" {
  description = "Public subnet IDs."
  value       = module.vpc.public_subnet_ids
}

output "private_app_subnet_ids" {
  description = "Private application subnet IDs."
  value       = module.vpc.private_app_subnet_ids
}

output "private_db_subnet_ids" {
  description = "Private database subnet IDs."
  value       = module.vpc.private_db_subnet_ids
}

output "frontend_instance_id" {
  description = "Frontend EC2 instance ID."
  value       = module.frontend.instance_id
}

output "frontend_public_ip" {
  description = "Frontend public IP."
  value       = module.frontend.public_ip
}

output "backend_instance_id" {
  description = "Backend EC2 instance ID."
  value       = module.backend.instance_id
}

output "backend_private_ip" {
  description = "Backend private IP."
  value       = module.backend.private_ip
}

output "database_instance_id" {
  description = "Database EC2 instance ID."
  value       = module.database.instance_id
}

output "database_private_ip" {
  description = "Database private IP."
  value       = module.database.private_ip
}

output "nat_gateway_ids" {
  description = "NAT Gateway IDs, if enabled."
  value       = module.vpc.nat_gateway_ids
}
