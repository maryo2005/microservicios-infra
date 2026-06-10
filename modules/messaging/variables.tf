###############################################################################
# Messaging Module - Input Variables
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

variable "ecs_task_role_arn" {
  description = "ARN of the ECS task IAM role to grant queue access. Leave empty to skip queue policy creation."
  type        = string
  default     = ""
}

variable "tags" {
  description = "Additional tags to apply to all resources in this module"
  type        = map(string)
  default     = {}
}
