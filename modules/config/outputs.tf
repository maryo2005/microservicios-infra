###############################################################################
# Config Module - Outputs
###############################################################################

output "parameter_arns" {
  description = "Map of SSM parameter names to their ARNs"
  value = {
    for key, param in aws_ssm_parameter.this : key => param.arn
  }
}

output "api_keys_secret_arn" {
  description = "ARN of the Secrets Manager secret containing external API keys"
  value       = aws_secretsmanager_secret.api_keys.arn
}

output "jwt_config_secret_arn" {
  description = "ARN of the Secrets Manager secret containing JWT configuration"
  value       = aws_secretsmanager_secret.jwt_config.arn
}
