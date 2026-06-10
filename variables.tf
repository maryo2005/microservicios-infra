# =============================================================================
# Microcreditos Infrastructure - Root Variables
# =============================================================================

# -----------------------------------------------------------------------------
# General
# -----------------------------------------------------------------------------
variable "project_name" {
  description = "Name of the project, used as prefix for all resource names"
  type        = string
  default     = "microcreditos"
}

variable "environment" {
  description = "Deployment environment (dev, staging, prod)"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be one of: dev, staging, prod."
  }
}

variable "aws_region" {
  description = "AWS region where resources will be deployed"
  type        = string
  default     = "us-east-1"
}

variable "domain_name" {
  description = "Primary domain name for the application"
  type        = string
  default     = "microcreditos.com"
}

# -----------------------------------------------------------------------------
# Notifications
# -----------------------------------------------------------------------------
variable "alert_email" {
  description = "Email address for infrastructure alerts and notifications"
  type        = string
}

# -----------------------------------------------------------------------------
# Database (RDS)
# -----------------------------------------------------------------------------
variable "db_instance_class" {
  description = "RDS instance class for the PostgreSQL database"
  type        = string
  default     = "db.t3.small"
}

variable "db_allocated_storage" {
  description = "Initial allocated storage in GB for the RDS instance"
  type        = number
  default     = 20
}

variable "db_max_allocated_storage" {
  description = "Maximum allocated storage in GB for RDS autoscaling"
  type        = number
  default     = 100
}

variable "db_name" {
  description = "Name of the default database to create in the RDS instance"
  type        = string
  default     = "microcreditos"
}

variable "db_username" {
  description = "Master username for the RDS database"
  type        = string
  default     = "dbadmin"
}

# -----------------------------------------------------------------------------
# ElastiCache (Redis)
# -----------------------------------------------------------------------------
variable "cache_node_type" {
  description = "ElastiCache node type for Redis cluster"
  type        = string
  default     = "cache.t3.small"
}

variable "redis_auth_token" {
  description = "Auth token (password) for Redis authentication. Must be at least 16 characters."
  type        = string
  sensitive   = true
}

# -----------------------------------------------------------------------------
# ECS (Fargate)
# -----------------------------------------------------------------------------
variable "ecs_task_cpu" {
  description = "CPU units for ECS Fargate tasks (256, 512, 1024, 2048, 4096)"
  type        = number
  default     = 512
}

variable "ecs_task_memory" {
  description = "Memory in MB for ECS Fargate tasks"
  type        = number
  default     = 1024
}

variable "ecs_desired_count" {
  description = "Desired number of ECS tasks running"
  type        = number
  default     = 2
}

variable "ecs_min_count" {
  description = "Minimum number of ECS tasks for autoscaling"
  type        = number
  default     = 1
}

variable "ecs_max_count" {
  description = "Maximum number of ECS tasks for autoscaling"
  type        = number
  default     = 10
}

# -----------------------------------------------------------------------------
# Safety
# -----------------------------------------------------------------------------
variable "enable_deletion_protection" {
  description = "Enable deletion protection on critical resources (RDS, ALB, etc.)"
  type        = bool
  default     = false
}
