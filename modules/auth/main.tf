################################################################################
# Auth Module - Cognito User Pool & Clients
# Manages authentication, authorization, and user management
################################################################################

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

locals {
  common_tags = {
    Environment = var.environment
    Project     = "microcreditos"
    ManagedBy   = "terraform"
    Module      = "auth"
  }
}

# ==============================================================================
# Cognito User Pool
# ==============================================================================

resource "aws_cognito_user_pool" "main" {
  name = "${var.name_prefix}-users"

  # --- MFA Configuration (mandatory for financial app) ---
  mfa_configuration = "ON"

  software_token_mfa_configuration {
    enabled = true
  }

  # --- Username & Verification ---
  username_attributes      = ["email"]
  auto_verified_attributes = ["email"]

  # --- Account Recovery ---
  account_recovery_setting {
    recovery_mechanism {
      name     = "verified_email"
      priority = 1
    }
  }

  # --- Password Policy (RNF_17 compliance) ---
  password_policy {
    minimum_length                   = 12
    require_lowercase                = true
    require_numbers                  = true
    require_symbols                  = true
    require_uppercase                = true
    temporary_password_validity_days = 7
  }

  # --- User Attributes Schema ---
  schema {
    name                     = "email"
    attribute_data_type      = "String"
    required                 = true
    mutable                  = true
    developer_only_attribute = false

    string_attribute_constraints {
      min_length = 5
      max_length = 254
    }
  }

  schema {
    name                     = "given_name"
    attribute_data_type      = "String"
    required                 = true
    mutable                  = true
    developer_only_attribute = false

    string_attribute_constraints {
      min_length = 1
      max_length = 50
    }
  }

  schema {
    name                     = "family_name"
    attribute_data_type      = "String"
    required                 = true
    mutable                  = true
    developer_only_attribute = false

    string_attribute_constraints {
      min_length = 1
      max_length = 50
    }
  }

  schema {
    name                     = "role"
    attribute_data_type      = "String"
    required                 = false
    mutable                  = true
    developer_only_attribute = false

    string_attribute_constraints {
      min_length = 1
      max_length = 50
    }
  }

  # --- Advanced Security ---
  user_pool_add_ons {
    advanced_security_mode = "ENFORCED"
  }

  # --- Email Configuration ---
  email_configuration {
    email_sending_account = "COGNITO_DEFAULT"
  }

  # --- Deletion Protection ---
  deletion_protection = var.enable_deletion_protection ? "ACTIVE" : "INACTIVE"

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-users"
  })
}

# ==============================================================================
# Cognito User Pool Domain (Hosted UI)
# ==============================================================================

resource "aws_cognito_user_pool_domain" "main" {
  domain       = var.name_prefix
  user_pool_id = aws_cognito_user_pool.main.id
}

# ==============================================================================
# Cognito User Pool Client - SPA (Public Client)
# ==============================================================================

resource "aws_cognito_user_pool_client" "spa" {
  name         = "${var.name_prefix}-spa-client"
  user_pool_id = aws_cognito_user_pool.main.id

  # SPA clients must NOT have a secret
  generate_secret = false

  # Auth flows
  explicit_auth_flows = [
    "ALLOW_USER_SRP_AUTH",
    "ALLOW_REFRESH_TOKEN_AUTH",
  ]

  # Identity providers
  supported_identity_providers = ["COGNITO"]

  # OAuth configuration
  callback_urls = [
    "https://${var.domain_name}/callback",
    "http://localhost:3000/callback",
  ]

  logout_urls = [
    "https://${var.domain_name}",
    "http://localhost:3000",
  ]

  allowed_oauth_flows                  = ["code"]
  allowed_oauth_scopes                 = ["openid", "email", "profile"]
  allowed_oauth_flows_user_pool_client = true

  # Token validity (RNF_17 compliance - short-lived access tokens)
  access_token_validity  = 15
  id_token_validity      = 15
  refresh_token_validity = 24

  token_validity_units {
    access_token  = "minutes"
    id_token      = "minutes"
    refresh_token = "hours"
  }

  # Security
  prevent_user_existence_errors = "ENABLED"
}

# ==============================================================================
# Cognito User Pool Client - Backend (Confidential Client)
# ==============================================================================

resource "aws_cognito_user_pool_client" "backend" {
  name         = "${var.name_prefix}-backend-client"
  user_pool_id = aws_cognito_user_pool.main.id

  # Backend clients use a secret for server-to-server auth
  generate_secret = true

  # Auth flows
  explicit_auth_flows = [
    "ALLOW_ADMIN_NO_SRP_AUTH",
    "ALLOW_REFRESH_TOKEN_AUTH",
  ]

  # Token validity (matching SPA client for consistency)
  access_token_validity  = 15
  id_token_validity      = 15
  refresh_token_validity = 24

  token_validity_units {
    access_token  = "minutes"
    id_token      = "minutes"
    refresh_token = "hours"
  }

  # Security
  prevent_user_existence_errors = "ENABLED"
}

# ==============================================================================
# Cognito User Groups (RBAC)
# ==============================================================================

resource "aws_cognito_user_group" "admin" {
  name         = "admin"
  user_pool_id = aws_cognito_user_pool.main.id
  description  = "Administrators with full access"
}

resource "aws_cognito_user_group" "user" {
  name         = "user"
  user_pool_id = aws_cognito_user_pool.main.id
  description  = "Regular users"
}
