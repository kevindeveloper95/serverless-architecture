variable "bucket_name" {
  description = "Nombre global único del bucket S3."
  type        = string
}

variable "tags" {
  description = "Tags comunes aplicados al bucket."
  type        = map(string)
  default     = {}
}
