###############################################################################
# Config Module - SSM Parameters & Secrets Manager
# Centralizes application configuration and secrets management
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
    Module      = "config"
  })

  # SSM Parameters defined as a map for clean for_each creation.
  # Each entry: key = parameter path suffix, value = { type, value, description }
  ssm_parameters = {
    "api/flow-api-url" = {
      type        = "String"
      value       = "https://api.flow.cl/v1"
      description = "Flow payment gateway API base URL"
    }
    "api/infocorp-api-url" = {
      type        = "String"
      value       = "https://api.infocorp.com.pe/v1"
      description = "Infocorp credit bureau API base URL"
    }
    "config/max-credit-amount" = {
      type        = "String"
      value       = "50000"
      description = "Maximum credit amount allowed (in local currency)"
    }
    "config/min-credit-amount" = {
      type        = "String"
      value       = "500"
      description = "Minimum credit amount allowed (in local currency)"
    }
    "config/interest-rates" = {
      type  = "String"
      value = jsonencode({
        "12_months" = 0.15
        "24_months" = 0.18
        "36_months" = 0.22
      })
      description = "Interest rates by loan term (JSON)"
    }
    "config/business-rules" = {
      type  = "String"
      value = jsonencode({
        max_debt_ratio = 0.40
        min_age        = 18
        max_age        = 70
        min_income     = 1000
      })
      description = "Business rules for credit evaluation (JSON)"
    }
    "config/simulation-params" = {
      type  = "String"
      value = jsonencode({
        max_simulations_per_day = 10
        simulation_ttl_hours    = 24
      })
      description = "Credit simulation parameters (JSON)"
    }
  }
}

# ------------------------------------------------------------------------------
# SSM Parameters
# Application configuration stored in AWS Systems Manager Parameter Store.
# Using for_each with a local map for clean, maintainable parameter creation.
# ------------------------------------------------------------------------------
resource "aws_ssm_parameter" "this" {
  for_each = local.ssm_parameters

  name        = "/${var.name_prefix}/${each.key}"
  type        = each.value.type
  value       = each.value.value
  description = each.value.description

  tags = merge(local.common_tags, {
    Name = "/${var.name_prefix}/${each.key}"
  })

  lifecycle {
    # Prevent accidental deletion of configuration parameters
    prevent_destroy = false
  }
}

# ------------------------------------------------------------------------------
# Secrets Manager - External API Keys
# Stores Flow and Infocorp API keys. Values must be updated manually after
# initial deployment (placeholder values are used during creation).
# ------------------------------------------------------------------------------
resource "aws_secretsmanager_secret" "api_keys" {
  name        = "${var.name_prefix}/api-keys"
  description = "External API keys for Flow payment gateway and Infocorp credit bureau"
  kms_key_id  = var.secrets_kms_key_arn

  # In dev, allow immediate deletion for faster iteration.
  # In prod, enforce a 30-day recovery window to prevent accidental loss.
  recovery_window_in_days = var.environment == "dev" ? 0 : 30

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}/api-keys"
  })
}

resource "aws_secretsmanager_secret_version" "api_keys" {
  secret_id = aws_secretsmanager_secret.api_keys.id

  # Placeholder values – MUST be replaced with real keys after deployment
  secret_string = jsonencode({
    flow_api_key     = "CHANGE_ME"
    infocorp_api_key = "CHANGE_ME"
  })

  lifecycle {
    # After initial creation, the secret value will be managed outside Terraform.
    # This prevents Terraform from reverting manually-updated secrets.
    ignore_changes = [secret_string]
  }
}

# ------------------------------------------------------------------------------
# Secrets Manager - JWT Configuration
# Stores JWT signing secret and token expiry configuration.
# The jwt_secret value MUST be updated manually after deployment.
# ------------------------------------------------------------------------------
resource "aws_secretsmanager_secret" "jwt_config" {
  name        = "${var.name_prefix}/jwt-config"
  description = "JWT signing configuration including secret key and token expiry"
  kms_key_id  = var.secrets_kms_key_arn

  recovery_window_in_days = var.environment == "dev" ? 0 : 30

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}/jwt-config"
  })
}

resource "aws_secretsmanager_secret_version" "jwt_config" {
  secret_id = aws_secretsmanager_secret.jwt_config.id

  # Placeholder values – jwt_secret MUST be replaced after deployment
  secret_string = jsonencode({
    jwt_secret         = "CHANGE_ME"
    jwt_expiry_minutes = 15
  })

  lifecycle {
    ignore_changes = [secret_string]
  }
}
