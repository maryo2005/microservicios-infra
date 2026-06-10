# =============================================================================
# Security Module - Variables
# =============================================================================

variable "project_name" {
  description = "Name of the project, used for resource naming"
  type        = string
}

variable "environment" {
  description = "Deployment environment (dev, staging, prod)"
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC where security groups will be created"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block of the VPC, used for VPC endpoint security group rules"
  type        = string
}

variable "app_port" {
  description = "Application port that ECS tasks listen on"
  type        = number
  default     = 8080
}

variable "account_id" {
  description = "AWS account ID, used for IAM policy ARN construction"
  type        = string
}

variable "aws_region" {
  description = "AWS region, used for IAM policy resource ARN construction"
  type        = string
}
