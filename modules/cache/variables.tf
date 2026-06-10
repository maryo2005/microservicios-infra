###############################################################################
# Cache Module - Variables
###############################################################################

# ------------------------------------------------------------------------------
# General
# ------------------------------------------------------------------------------

variable "name_prefix" {
  description = "Prefix used for naming all resources (e.g. microcreditos-dev)"
  type        = string
}

variable "environment" {
  description = "Deployment environment identifier (e.g. dev, staging, prod)"
  type        = string
}

variable "project" {
  description = "Project name used for resource tagging"
  type        = string
  default     = "microcreditos"
}

# ------------------------------------------------------------------------------
# Networking
# ------------------------------------------------------------------------------

variable "private_data_subnet_ids" {
  description = "List of private data-tier subnet IDs for the ElastiCache subnet group"
  type        = list(string)
}

variable "elasticache_security_group_id" {
  description = "Security group ID attached to the ElastiCache Redis replication group"
  type        = string
}

# ------------------------------------------------------------------------------
# Redis Configuration
# ------------------------------------------------------------------------------

variable "cache_node_type" {
  description = "ElastiCache node instance type (e.g. cache.t4g.micro, cache.r6g.large)"
  type        = string
  default     = "cache.t4g.micro"
}

variable "enable_multi_az" {
  description = "Enable Multi-AZ with automatic failover for the Redis replication group"
  type        = bool
  default     = false
}

variable "redis_auth_token" {
  description = "Auth token (password) for Redis authentication. Must be at least 16 characters."
  type        = string
  sensitive   = true
}

# ------------------------------------------------------------------------------
# Notifications
# ------------------------------------------------------------------------------

variable "sns_topic_arn" {
  description = "ARN of the SNS topic for ElastiCache event notifications (empty string to disable)"
  type        = string
  default     = ""
}

# ------------------------------------------------------------------------------
# Observability
# ------------------------------------------------------------------------------

variable "log_retention_days" {
  description = "Number of days to retain CloudWatch logs for Redis slow-log and engine-log"
  type        = number
  default     = 30
}
