###############################################################################
# Cache Module - Outputs
###############################################################################

output "redis_endpoint" {
  description = "Primary endpoint address of the Redis replication group"
  value       = aws_elasticache_replication_group.main.primary_endpoint_address
}

output "redis_port" {
  description = "Port number the Redis cluster is listening on"
  value       = aws_elasticache_replication_group.main.port
}

output "redis_replication_group_id" {
  description = "ID of the ElastiCache Redis replication group"
  value       = aws_elasticache_replication_group.main.id
}

output "redis_replication_group_arn" {
  description = "ARN of the ElastiCache Redis replication group"
  value       = aws_elasticache_replication_group.main.arn
}
