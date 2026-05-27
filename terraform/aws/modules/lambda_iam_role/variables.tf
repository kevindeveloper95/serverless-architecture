variable "project_name" {
  description = "Nombre del proyecto (usado en el nombre del rol)."
  type        = string
}

variable "environment" {
  description = "Entorno de despliegue (dev, staging, prod)."
  type        = string
}

variable "role_name" {
  description = "Nombre del rol IAM. Si es null, se genera como <project>-<environment>-lambda."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags comunes aplicados al rol."
  type        = map(string)
  default     = {}
}
