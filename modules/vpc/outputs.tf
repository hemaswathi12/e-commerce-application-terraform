output "vpc_id" {
  description = "The ID of the VPC"
  value       = aws_vpc.main.id
}

output "vpc_cidr_block" {
  description = "The CIDR block of the VPC"
  value       = aws_vpc.main.cidr_block
}

output "public_subnet_ids" {
  description = "List of public subnet IDs"
  value       = aws_subnet.public[*].id
}

output "app_subnet_ids" {
  description = "List of private application subnet IDs"
  value       = aws_subnet.app_private[*].id
}

output "db_subnet_ids" {
  description = "List of private database subnet IDs"
  value       = aws_subnet.db_private[*].id
}
