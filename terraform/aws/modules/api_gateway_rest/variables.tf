variable "api_name" {
  description = "Nombre de la API REST."
  type        = string
}

variable "stage_name" {
  description = "Nombre del stage de despliegue."
  type        = string
  default     = "prod"
}

variable "resource_path" {
  description = "Ruta del recurso (ej. recipes)."
  type        = string
  default     = "recipes"
}

variable "addrecipe_invoke_arn" {
  description = "Invoke ARN de la Lambda addrecipe."
  type        = string
}

variable "getrecipe_invoke_arn" {
  description = "Invoke ARN de la Lambda getrecipe."
  type        = string
}

variable "addrecipe_function_name" {
  description = "Nombre de la función Lambda addrecipe."
  type        = string
}

variable "getrecipe_function_name" {
  description = "Nombre de la función Lambda getrecipe."
  type        = string
}

variable "tags" {
  description = "Tags comunes aplicados a la API."
  type        = map(string)
  default     = {}
}
