###############################################################################
# Compute Module - Variables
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

variable "vpc_id" {
  description = "ID of the VPC where resources will be deployed"
  type        = string
}

variable "public_subnet_ids" {
  description = "List of public subnet IDs for the ALB placement"
  type        = list(string)
}

variable "private_app_subnet_ids" {
  description = "List of private application subnet IDs for ECS tasks"
  type        = list(string)
}

# ------------------------------------------------------------------------------
# Security
# ------------------------------------------------------------------------------

variable "alb_security_group_id" {
  description = "Security group ID attached to the Application Load Balancer"
  type        = string
}

variable "ecs_security_group_id" {
  description = "Security group ID attached to ECS Fargate tasks"
  type        = string
}

variable "certificate_arn" {
  description = "ACM certificate ARN for the HTTPS listener on the ALB"
  type        = string
}

variable "waf_acl_arn" {
  description = "ARN of the WAFv2 Web ACL to associate with the ALB"
  type        = string
}

# ------------------------------------------------------------------------------
# IAM
# ------------------------------------------------------------------------------

variable "ecs_execution_role_arn" {
  description = "ARN of the ECS task execution role (used by the ECS agent to pull images and write logs)"
  type        = string
}

variable "ecs_task_role_arn" {
  description = "ARN of the ECS task role (used by the application container at runtime)"
  type        = string
}

# ------------------------------------------------------------------------------
# ECS Configuration
# ------------------------------------------------------------------------------

variable "ecs_task_cpu" {
  description = "CPU units for the ECS Fargate task (256, 512, 1024, 2048, 4096)"
  type        = number
  default     = 512
}

variable "ecs_task_memory" {
  description = "Memory in MiB for the ECS Fargate task"
  type        = number
  default     = 1024
}

variable "ecs_desired_count" {
  description = "Initial desired number of ECS tasks to run"
  type        = number
  default     = 2
}

variable "ecs_min_count" {
  description = "Minimum number of ECS tasks for auto-scaling"
  type        = number
  default     = 1
}

variable "ecs_max_count" {
  description = "Maximum number of ECS tasks for auto-scaling"
  type        = number
  default     = 6
}

# ------------------------------------------------------------------------------
# Container Configuration
# ------------------------------------------------------------------------------

variable "container_image" {
  description = "Docker image URI for the application container (e.g. ECR repository URI with tag)"
  type        = string
  default     = "nginx:latest"
}

variable "container_environment" {
  description = "List of environment variable maps ({name, value}) injected into the container"
  type = list(object({
    name  = string
    value = string
  }))
  default = []
}

variable "container_secrets" {
  description = "List of secret maps ({name, valueFrom}) injected into the container from SSM/Secrets Manager"
  type = list(object({
    name      = string
    valueFrom = string
  }))
  default = []
}

# ------------------------------------------------------------------------------
# Observability
# ------------------------------------------------------------------------------

variable "log_retention_days" {
  description = "Number of days to retain CloudWatch logs for the ECS service"
  type        = number
  default     = 30
}

# ------------------------------------------------------------------------------
# Protection
# ------------------------------------------------------------------------------

variable "enable_deletion_protection" {
  description = "Enable deletion protection on the ALB to prevent accidental destruction"
  type        = bool
  default     = false
}
