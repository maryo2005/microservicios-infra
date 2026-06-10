################################################################################
# CDN Module - Input Variables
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
  description = "Primary domain name for the application (e.g., microcreditos.example.com)"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9.-]+[a-z0-9]$", var.domain_name))
    error_message = "domain_name must be a valid domain name."
  }
}

variable "use_existing_zone" {
  description = "Whether to use an existing Route 53 hosted zone (true) or create a new one (false)"
  type        = bool
  default     = false
}

variable "frontend_bucket_id" {
  description = "The ID (name) of the frontend S3 bucket"
  type        = string
}

variable "frontend_bucket_arn" {
  description = "The ARN of the frontend S3 bucket"
  type        = string
}

variable "frontend_bucket_regional_domain_name" {
  description = "The regional domain name of the frontend S3 bucket (used as CloudFront origin)"
  type        = string
}

variable "alb_dns_name" {
  description = "The DNS name of the Application Load Balancer for the API backend origin"
  type        = string
}

variable "alb_zone_id" {
  description = "The hosted zone ID of the Application Load Balancer (used for Route 53 alias records)"
  type        = string
}

variable "waf_cloudfront_acl_arn" {
  description = "ARN of the WAFv2 Web ACL to associate with CloudFront distribution (leave empty to disable WAF)"
  type        = string
  default     = ""
}

variable "cloudfront_price_class" {
  description = "CloudFront price class. PriceClass_100 is cheapest (US, Canada, Europe)"
  type        = string
  default     = "PriceClass_100"

  validation {
    condition     = contains(["PriceClass_100", "PriceClass_200", "PriceClass_All"], var.cloudfront_price_class)
    error_message = "cloudfront_price_class must be one of: PriceClass_100, PriceClass_200, PriceClass_All."
  }
}
