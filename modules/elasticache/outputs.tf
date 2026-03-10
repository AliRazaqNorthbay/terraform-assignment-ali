output "primary_endpoint_address" {
  value       = aws_elasticache_replication_group.this.primary_endpoint_address
  description = "Redis primary endpoint"
}

output "reader_endpoint_address" {
  value       = aws_elasticache_replication_group.this.reader_endpoint_address
  description = "Redis reader endpoint"
}

output "replication_group_id" {
  value       = aws_elasticache_replication_group.this.id
  description = "Redis replication group ID"
}

