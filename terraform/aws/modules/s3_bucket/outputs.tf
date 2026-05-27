output "bucket_id" {
  description = "ID del bucket S3."
  value       = aws_s3_bucket.this.id
}

output "bucket_arn" {
  description = "ARN del bucket S3."
  value       = aws_s3_bucket.this.arn
}

output "bucket_name" {
  description = "Nombre del bucket S3."
  value       = aws_s3_bucket.this.bucket
}

output "bucket_regional_domain_name" {
  description = "Domain name regional del bucket (origen REST para CloudFront)."
  value       = aws_s3_bucket.this.bucket_regional_domain_name
}
