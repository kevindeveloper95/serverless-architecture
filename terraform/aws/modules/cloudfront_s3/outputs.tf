output "distribution_id" {
  description = "ID de la distribución CloudFront."
  value       = aws_cloudfront_distribution.this.id
}

output "distribution_arn" {
  description = "ARN de la distribución CloudFront."
  value       = aws_cloudfront_distribution.this.arn
}

output "domain_name" {
  description = "Dominio de CloudFront (ej. d111111abcdef8.cloudfront.net)."
  value       = aws_cloudfront_distribution.this.domain_name
}

output "website_url" {
  description = "URL HTTPS del sitio."
  value       = "https://${aws_cloudfront_distribution.this.domain_name}"
}
