###############################################################################
# Observability Module - Input Variables
###############################################################################

variable "name_prefix" {
  description = "Prefix for all resource names (e.g. microcreditos-dev)"
  type        = string

  validation {
    condition     = length(var.name_prefix) > 0 && length(var.name_prefix) <= 80
    error_message = "name_prefix must be between 1 and 80 characters."
  }
}

variable "environment" {
  description = "Deployment environment identifier (e.g. dev, staging, prod)"
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be one of: dev, staging, prod."
  }
}

variable "alert_email" {
  description = "Email address for CloudWatch alarm notifications. Leave empty to skip email subscription."
  type        = string
  default     = ""
}

variable "ecs_cluster_name" {
  description = "Name of the ECS cluster to monitor"
  type        = string
}

variable "ecs_service_name" {
  description = "Name of the ECS service to monitor"
  type        = string
}

variable "db_instance_id" {
  description = "RDS database instance identifier to monitor"
  type        = string
}

variable "alb_arn_suffix" {
  description = "ALB ARN suffix for CloudWatch metrics (e.g. app/my-alb/50dc6c495c0c9188). Not the full ARN."
  type        = string
}

variable "redis_replication_group_id" {
  description = "ElastiCache Redis replication group ID to monitor"
  type        = string
}

variable "sqs_queue_name" {
  description = "Name of the main SQS queue to monitor"
  type        = string
}

variable "sqs_dlq_name" {
  description = "Name of the SQS dead letter queue to monitor"
  type        = string
}

variable "aws_region" {
  description = "AWS region for dashboard widget configuration"
  type        = string
}

variable "tags" {
  description = "Additional tags to apply to all resources in this module"
  type        = map(string)
  default     = {}
}
