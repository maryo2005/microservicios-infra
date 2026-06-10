################################################################################
# CDN Module - Outputs
################################################################################

output "cloudfront_distribution_id" {
  description = "The ID of the CloudFront distribution"
  value       = aws_cloudfront_distribution.main.id
}

output "cloudfront_distribution_arn" {
  description = "The ARN of the CloudFront distribution"
  value       = aws_cloudfront_distribution.main.arn
}

output "cloudfront_domain_name" {
  description = "The domain name of the CloudFront distribution (e.g., d1234.cloudfront.net)"
  value       = aws_cloudfront_distribution.main.domain_name
}

output "certificate_arn" {
  description = "The ARN of the ACM certificate used by CloudFront"
  value       = aws_acm_certificate.main.arn
}

output "route53_zone_id" {
  description = "The ID of the Route 53 hosted zone"
  value       = local.zone_id
}

output "route53_name_servers" {
  description = "The name servers for the Route 53 hosted zone (configure these at your domain registrar)"
  value       = var.use_existing_zone ? data.aws_route53_zone.existing[0].name_servers : aws_route53_zone.main[0].name_servers
}
