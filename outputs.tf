output "vpc_id" {
  description = "ID of the production infrastructure VPC"
  value       = module.network.vpc_id
}

output "public_subnet_ids" {
  description = "IDs of public subnets"
  value       = module.network.public_subnet_ids
}

output "private_subnet_ids" {
  description = "IDs of private subnets"
  value       = module.network.private_subnet_ids
}

output "availability_zones" {
  description = "Availability zones used by the network"
  value       = local.availability_zones
}



output "application_security_group_id" {
  description = "ID of the application security group"
  value       = module.network.application_security_group_id
}
