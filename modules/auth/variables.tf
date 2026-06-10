################################################################################
# Auth Module - Input Variables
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

variable "domain_name" {
  description = "Primary domain name for the application, used in OAuth callback URLs (e.g., microcreditos.example.com)"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9.-]+[a-z0-9]$", var.domain_name))
    error_message = "domain_name must be a valid domain name."
  }
}

variable "enable_deletion_protection" {
  description = "Enable deletion protection for the Cognito User Pool (recommended for prod)"
  type        = bool
  default     = true
}
