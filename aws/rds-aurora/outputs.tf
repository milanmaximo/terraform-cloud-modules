output "cluster_id" {
  description = "The RDS cluster identifier"
  value       = aws_rds_cluster.main.id
}

output "cluster_arn" {
  description = "The RDS cluster ARN"
  value       = aws_rds_cluster.main.arn
}

output "cluster_endpoint" {
  description = "Writer endpoint for the cluster"
  value       = aws_rds_cluster.main.endpoint
}

output "cluster_reader_endpoint" {
  description = "Reader endpoint for the cluster"
  value       = aws_rds_cluster.main.reader_endpoint
}

output "cluster_port" {
  description = "The database port"
  value       = aws_rds_cluster.main.port
}

output "cluster_database_name" {
  description = "The database name"
  value       = aws_rds_cluster.main.database_name
}

output "cluster_master_username" {
  description = "The master username"
  value       = aws_rds_cluster.main.master_username
  sensitive   = true
}

output "security_group_id" {
  description = "Security group ID for the cluster"
  value       = aws_security_group.main.id
}

output "cluster_instances" {
  description = "Map of cluster instance identifiers"
  value       = { for idx, instance in aws_rds_cluster_instance.main : idx => instance.id }
}
