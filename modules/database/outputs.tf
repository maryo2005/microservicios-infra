###############################################################################
# Database Module - Outputs
###############################################################################

# ------------------------------------------------------------------------------
# RDS Instance
# ------------------------------------------------------------------------------

output "db_instance_id" {
  description = "Identifier of the RDS PostgreSQL instance"
  value       = aws_db_instance.main.id
}

output "db_instance_arn" {
  description = "ARN of the RDS PostgreSQL instance"
  value       = aws_db_instance.main.arn
}

output "db_endpoint" {
  description = "Connection endpoint of the RDS instance (host:port)"
  value       = aws_db_instance.main.endpoint
}

output "db_port" {
  description = "Port number the RDS instance is listening on"
  value       = aws_db_instance.main.port
}

output "db_name" {
  description = "Name of the default database created on the RDS instance"
  value       = aws_db_instance.main.db_name
}

# ------------------------------------------------------------------------------
# RDS Proxy
# ------------------------------------------------------------------------------

output "rds_proxy_endpoint" {
  description = "Endpoint of the RDS Proxy for application connections"
  value       = aws_db_proxy.main.endpoint
}

output "rds_proxy_arn" {
  description = "ARN of the RDS Proxy"
  value       = aws_db_proxy.main.arn
}

# ------------------------------------------------------------------------------
# Secrets
# ------------------------------------------------------------------------------

output "db_master_secret_arn" {
  description = "ARN of the Secrets Manager secret containing the RDS master user credentials"
  value       = aws_db_instance.main.master_user_secret[0].secret_arn
}
