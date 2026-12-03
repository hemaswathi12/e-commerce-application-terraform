output "cluster_id" {
  description = "The ID of the Aurora cluster"
  value       = aws_rds_cluster.aurora.id
}

output "cluster_endpoint" {
  description = "The cluster writer endpoint for Aurora MySQL"
  value       = aws_rds_cluster.aurora.endpoint
}

output "reader_endpoint" {
  description = "The cluster reader endpoint for Aurora MySQL"
  value       = aws_rds_cluster.aurora.reader_endpoint
}

output "database_name" {
  description = "The name of the database"
  value       = aws_rds_cluster.aurora.database_name
}

output "database_port" {
  description = "The port Aurora MySQL listens on"
  value       = aws_rds_cluster.aurora.port
}
