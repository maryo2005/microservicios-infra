################################################################################
# Auth Module - Outputs
################################################################################

output "user_pool_id" {
  description = "The ID of the Cognito User Pool"
  value       = aws_cognito_user_pool.main.id
}

output "user_pool_arn" {
  description = "The ARN of the Cognito User Pool"
  value       = aws_cognito_user_pool.main.arn
}

output "user_pool_endpoint" {
  description = "The endpoint URL of the Cognito User Pool (for JWT validation)"
  value       = aws_cognito_user_pool.main.endpoint
}

output "spa_client_id" {
  description = "The client ID for the SPA (public) Cognito User Pool client"
  value       = aws_cognito_user_pool_client.spa.id
}

output "backend_client_id" {
  description = "The client ID for the backend (confidential) Cognito User Pool client"
  value       = aws_cognito_user_pool_client.backend.id
}

output "backend_client_secret" {
  description = "The client secret for the backend Cognito User Pool client"
  value       = aws_cognito_user_pool_client.backend.client_secret
  sensitive   = true
}

output "user_pool_domain" {
  description = "The Cognito hosted domain for the User Pool (for OAuth endpoints)"
  value       = aws_cognito_user_pool_domain.main.domain
}
