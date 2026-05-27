variable "table_name" {
  description = "Nombre de la tabla DynamoDB."
  type        = string
  default     = "recipes"
}

variable "hash_key" {
  description = "Nombre de la clave de partición."
  type        = string
  default     = "id"
}

variable "tags" {
  description = "Tags comunes aplicados a la tabla."
  type        = map(string)
  default     = {}
}
