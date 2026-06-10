###############################################################################
# Backup Module - Input Variables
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
  description = "Deployment environment identifier (e.g. dev, staging, prod). Controls weekly backup rule and vault lock."
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be one of: dev, staging, prod."
  }
}

variable "backup_kms_key_arn" {
  description = "ARN of the KMS key used to encrypt the backup vault"
  type        = string
}

variable "backup_role_arn" {
  description = "ARN of the IAM role that AWS Backup uses to perform backup and restore operations"
  type        = string
}

variable "tags" {
  description = "Additional tags to apply to all resources in this module"
  type        = map(string)
  default     = {}
}
