###############################################################################
# Backup Module - AWS Backup Vault, Plan & Selection
# Provides automated backup management with tag-based resource selection
###############################################################################

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# ------------------------------------------------------------------------------
# Local values
# ------------------------------------------------------------------------------
locals {
  common_tags = merge(var.tags, {
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "backup"
  })

  is_prod = var.environment == "prod"
}

# ------------------------------------------------------------------------------
# Backup Vault
# Encrypted storage for all backup recovery points.
# Uses a dedicated KMS key for encryption at rest.
# ------------------------------------------------------------------------------
resource "aws_backup_vault" "this" {
  name        = "${var.name_prefix}-vault"
  kms_key_arn = var.backup_kms_key_arn

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-vault"
  })
}

# ------------------------------------------------------------------------------
# Backup Vault Lock (Production only)
# Enforces retention policies at the vault level to prevent accidental or
# malicious deletion of backups. Only applied in production.
# ------------------------------------------------------------------------------
resource "aws_backup_vault_lock_configuration" "this" {
  count = local.is_prod ? 1 : 0

  backup_vault_name = aws_backup_vault.this.name
  min_retention_days = 7
  max_retention_days = 365
}

# ------------------------------------------------------------------------------
# Backup Plan
# Defines backup schedules:
#   - Daily: Every day at 5 AM UTC, retained for 30 days
#   - Weekly (prod only): Sundays at 5 AM UTC, retained for 90 days
# ------------------------------------------------------------------------------
resource "aws_backup_plan" "this" {
  name = "${var.name_prefix}-backup-plan"

  # Rule 1 - Daily backup
  rule {
    rule_name         = "daily-backup"
    target_vault_name = aws_backup_vault.this.name

    # Daily at 5:00 AM UTC
    schedule = "cron(0 5 * * ? *)"

    # Backup must start within 60 minutes of scheduled time
    start_window = 60

    # Backup must complete within 180 minutes (3 hours)
    completion_window = 180

    lifecycle {
      # Keep daily backups for 30 days
      delete_after = 30
    }

    recovery_point_tags = merge(local.common_tags, {
      BackupType = "daily"
    })
  }

  # Rule 2 - Weekly backup (production only)
  dynamic "rule" {
    for_each = local.is_prod ? [1] : []

    content {
      rule_name         = "weekly-backup"
      target_vault_name = aws_backup_vault.this.name

      # Every Sunday at 5:00 AM UTC
      schedule = "cron(0 5 ? * SUN *)"

      start_window      = 60
      completion_window  = 180

      lifecycle {
        # Keep weekly backups for 90 days
        delete_after = 90
      }

      recovery_point_tags = merge(local.common_tags, {
        BackupType = "weekly"
      })
    }
  }

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-backup-plan"
  })
}

# ------------------------------------------------------------------------------
# Backup Selection (Tag-based)
# Automatically backs up any resource tagged with Backup=true.
# This approach is more flexible than explicit ARN lists – simply tag new
# resources to include them in the backup plan.
# ------------------------------------------------------------------------------
resource "aws_backup_selection" "this" {
  name         = "${var.name_prefix}-selection"
  iam_role_arn = var.backup_role_arn
  plan_id      = aws_backup_plan.this.id

  selection_tag {
    type  = "STRINGEQUALS"
    key   = "Backup"
    value = "true"
  }
}
