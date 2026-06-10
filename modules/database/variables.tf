###############################################################################
# Database Module - Variables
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
  description = "List of private data-tier subnet IDs for the RDS subnet group and RDS Proxy"
  type        = list(string)
}

variable "rds_security_group_id" {
  description = "Security group ID attached to the RDS instance and RDS Proxy"
  type        = string
}

# ------------------------------------------------------------------------------
# Encryption
# ------------------------------------------------------------------------------

variable "rds_kms_key_arn" {
  description = "ARN of the KMS key used for RDS storage encryption and Secrets Manager"
  type        = string
}

# ------------------------------------------------------------------------------
# RDS Instance Configuration
# ------------------------------------------------------------------------------

variable "db_instance_class" {
  description = "RDS instance class (e.g. db.t4g.micro, db.r6g.large)"
  type        = string
  default     = "db.t4g.micro"
}

variable "db_allocated_storage" {
  description = "Initial allocated storage in GiB for the RDS instance"
  type        = number
  default     = 20
}

variable "db_max_allocated_storage" {
  description = "Maximum storage in GiB for RDS autoscaling (set to 0 to disable)"
  type        = number
  default     = 100
}

variable "db_name" {
  description = "Name of the default database to create on the RDS instance"
  type        = string
  default     = "microcreditos"
}

variable "db_username" {
  description = "Master username for the RDS instance"
  type        = string
  default     = "dbadmin"
}

# ------------------------------------------------------------------------------
# High Availability
# ------------------------------------------------------------------------------

variable "enable_multi_az" {
  description = "Enable Multi-AZ deployment for the RDS instance (recommended for production)"
  type        = bool
  default     = false
}

# ------------------------------------------------------------------------------
# Backup & Maintenance
# ------------------------------------------------------------------------------

variable "backup_retention_period" {
  description = "Number of days to retain automated RDS backups (0 to disable)"
  type        = number
  default     = 7
}

# ------------------------------------------------------------------------------
# Protection
# ------------------------------------------------------------------------------

variable "enable_deletion_protection" {
  description = "Enable deletion protection on the RDS instance to prevent accidental destruction"
  type        = bool
  default     = false
}

# ------------------------------------------------------------------------------
# Monitoring
# ------------------------------------------------------------------------------

variable "rds_monitoring_role_arn" {
  description = "ARN of the IAM role for RDS Enhanced Monitoring"
  type        = string
}
