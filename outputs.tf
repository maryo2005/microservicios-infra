# =============================================================================
# Microcreditos Infrastructure - Root Outputs
# =============================================================================

# -----------------------------------------------------------------------------
# Networking
# -----------------------------------------------------------------------------
output "vpc_id" {
  description = "ID of the VPC"
  value       = module.networking.vpc_id
}

output "vpc_cidr_block" {
  description = "CIDR block of the VPC"
  value       = module.networking.vpc_cidr_block
}

output "public_subnet_ids" {
  description = "List of public subnet IDs"
  value       = module.networking.public_subnet_ids
}

output "private_app_subnet_ids" {
  description = "List of private application subnet IDs"
  value       = module.networking.private_app_subnet_ids
}

output "private_data_subnet_ids" {
  description = "List of private data subnet IDs"
  value       = module.networking.private_data_subnet_ids
}

output "nat_gateway_ids" {
  description = "List of NAT Gateway IDs"
  value       = module.networking.nat_gateway_ids
}

# -----------------------------------------------------------------------------
# Security - Security Groups
# -----------------------------------------------------------------------------
output "alb_security_group_id" {
  description = "Security group ID for the Application Load Balancer"
  value       = module.security.alb_sg_id
}

output "ecs_tasks_security_group_id" {
  description = "Security group ID for ECS tasks"
  value       = module.security.ecs_tasks_sg_id
}

output "rds_security_group_id" {
  description = "Security group ID for the RDS database"
  value       = module.security.rds_sg_id
}

output "elasticache_security_group_id" {
  description = "Security group ID for ElastiCache Redis"
  value       = module.security.elasticache_sg_id
}

output "vpc_endpoints_security_group_id" {
  description = "Security group ID for VPC endpoints"
  value       = module.security.vpc_endpoints_sg_id
}

# -----------------------------------------------------------------------------
# Security - KMS Keys
# -----------------------------------------------------------------------------
output "rds_kms_key_arn" {
  description = "ARN of the KMS key used for RDS encryption"
  value       = module.security.rds_kms_key_arn
}

output "s3_kms_key_arn" {
  description = "ARN of the KMS key used for S3 encryption"
  value       = module.security.s3_kms_key_arn
}

output "secrets_kms_key_arn" {
  description = "ARN of the KMS key used for Secrets Manager encryption"
  value       = module.security.secrets_kms_key_arn
}

output "backup_kms_key_arn" {
  description = "ARN of the KMS key used for AWS Backup encryption"
  value       = module.security.backup_kms_key_arn
}

# -----------------------------------------------------------------------------
# Security - IAM Roles
# -----------------------------------------------------------------------------
output "ecs_task_execution_role_arn" {
  description = "ARN of the ECS task execution IAM role"
  value       = module.security.ecs_task_execution_role_arn
}

output "ecs_task_role_arn" {
  description = "ARN of the ECS task IAM role"
  value       = module.security.ecs_task_role_arn
}

output "rds_monitoring_role_arn" {
  description = "ARN of the RDS enhanced monitoring IAM role"
  value       = module.security.rds_monitoring_role_arn
}

output "backup_role_arn" {
  description = "ARN of the AWS Backup service IAM role"
  value       = module.security.backup_role_arn
}

output "vpc_flow_logs_role_arn" {
  description = "ARN of the VPC Flow Logs IAM role"
  value       = aws_iam_role.vpc_flow_logs.arn
}

# -----------------------------------------------------------------------------
# Security - WAF
# -----------------------------------------------------------------------------
output "waf_acl_arn" {
  description = "ARN of the WAF Web ACL for ALB association"
  value       = module.security.waf_acl_arn
}
