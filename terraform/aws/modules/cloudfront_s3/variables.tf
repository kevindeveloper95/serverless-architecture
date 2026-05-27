variable "bucket_id" {
  description = "ID del bucket S3 origen."
  type        = string
}

variable "bucket_arn" {
  description = "ARN del bucket S3 origen."
  type        = string
}

variable "bucket_regional_domain_name" {
  description = "Domain name regional del bucket S3."
  type        = string
}

variable "comment" {
  description = "Comentario de la distribución CloudFront."
  type        = string
  default     = "Ritual Roast frontend"
}

variable "tags" {
  description = "Tags aplicados a la distribución."
  type        = map(string)
  default     = {}
}
