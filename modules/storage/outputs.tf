################################################################################
# Storage Module - Outputs
################################################################################

# --- Frontend Bucket ---

output "frontend_bucket_id" {
  description = "The ID (name) of the frontend S3 bucket"
  value       = aws_s3_bucket.frontend.id
}

output "frontend_bucket_arn" {
  description = "The ARN of the frontend S3 bucket"
  value       = aws_s3_bucket.frontend.arn
}

output "frontend_bucket_regional_domain_name" {
  description = "The regional domain name of the frontend S3 bucket (used by CloudFront OAC)"
  value       = aws_s3_bucket.frontend.bucket_regional_domain_name
}

# --- Documents Bucket ---

output "documents_bucket_id" {
  description = "The ID (name) of the documents S3 bucket"
  value       = aws_s3_bucket.documents.id
}

output "documents_bucket_arn" {
  description = "The ARN of the documents S3 bucket"
  value       = aws_s3_bucket.documents.arn
}

# --- ECR Repository ---

output "ecr_repository_url" {
  description = "The URL of the ECR repository for pushing/pulling API container images"
  value       = aws_ecr_repository.api.repository_url
}

output "ecr_repository_arn" {
  description = "The ARN of the ECR repository"
  value       = aws_ecr_repository.api.arn
}
