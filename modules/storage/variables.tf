################################################################################
# Storage Module - Input Variables
################################################################################

variable "name_prefix" {
  description = "Prefix for all resource names, typically project-environment (e.g., microcreditos-dev)"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]*[a-z0-9]$", var.name_prefix))
    error_message = "name_prefix must contain only lowercase letters, numbers, and hyphens, and cannot start or end with a hyphen."
  }
}

variable "environment" {
  description = "Deployment environment (dev, staging, prod)"
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be one of: dev, staging, prod."
  }
}

variable "s3_kms_key_arn" {
  description = "ARN of the KMS key used for S3 bucket and ECR repository encryption"
  type        = string

  validation {
    condition     = can(regex("^arn:aws:kms:", var.s3_kms_key_arn))
    error_message = "s3_kms_key_arn must be a valid KMS key ARN."
  }
}
